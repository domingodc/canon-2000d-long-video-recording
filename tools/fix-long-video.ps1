param([string]$In,[string]$Out)
# SPDX-License-Identifier: GPL-2.0-or-later
# Repairs the index of a Canon MOV over 4 GB. It only reads the original and writes a new copy.
# Arregla el indice de un video de Canon de mas de 4 GB. Solo lee el original y crea una copia nueva.
$ErrorActionPreference='Stop'
Add-Type -TypeDefinition @'
using System; using System.IO; using System.Collections.Generic; using System.Text;
public static class MovFix {
  static uint U32(byte[] b,long o){return ((uint)b[o]<<24)|((uint)b[o+1]<<16)|((uint)b[o+2]<<8)|b[o+3];}
  static void P32(byte[] b,long o,uint v){b[o]=(byte)(v>>24);b[o+1]=(byte)(v>>16);b[o+2]=(byte)(v>>8);b[o+3]=(byte)v;}
  static void P64(byte[] b,long o,ulong v){P32(b,o,(uint)(v>>32));P32(b,o+4,(uint)v);}
  static string T(byte[] b,long o){return Encoding.ASCII.GetString(b,(int)o,4);}
  static byte[] Rd(FileStream f,long o,int n){byte[] b=new byte[n];f.Position=o;int g=0;while(g<n){int r=f.Read(b,g,n-g);if(r<=0)throw new Exception("short read");g+=r;}return b;}
  static bool Known(string t){return t=="moov"||t=="free"||t=="skip"||t=="wide"||t=="udta"||t=="uuid"||t=="ftyp";}
  static List<ulong[]> tabs=new List<ulong[]>();
  static int wraps=0;
  // copy of an atom tree with every stco turned into co64
  static byte[] Conv(byte[] b,int s,int e){
    MemoryStream m=new MemoryStream();
    int p=s;
    while(p<e){
      if(e-p<8){m.Write(b,p,e-p);break;}
      uint z=U32(b,p); string t=T(b,p+4);
      if(z==0){m.Write(b,p,e-p);break;}
      if(z<8||p+z>e)throw new Exception("bad atom "+t+" at "+p);
      if(t=="trak"||t=="mdia"||t=="minf"||t=="stbl"){
        byte[] c=Conv(b,p+8,(int)(p+z)); byte[] h=new byte[8]; P32(h,0,(uint)c.Length+8); Array.Copy(b,p+4,h,4,4);
        m.Write(h,0,8); m.Write(c,0,c.Length);
      } else if(t=="stco"){
        uint n=U32(b,p+12); if(16+(long)n*4>z)throw new Exception("bad stco");
        ulong[] a=new ulong[n]; ulong hi=0; uint prev=0;
        for(uint i=0;i<n;i++){uint v=U32(b,p+16+i*4); if(i>0&&v<prev){hi+=0x100000000UL;wraps++;} prev=v; a[i]=hi+v;}
        tabs.Add(a);
        byte[] o=new byte[16+n*8]; P32(o,0,(uint)o.Length); o[4]=(byte)'c';o[5]=(byte)'o';o[6]=(byte)'6';o[7]=(byte)'4'; P32(o,8,U32(b,p+8)); P32(o,12,n);
        m.Write(o,0,o.Length);
      } else m.Write(b,p,(int)z);
      p+=(int)z;
    }
    return m.ToArray();
  }
  static void Find(byte[] b,int s,int e,Dictionary<string,int> d){
    int p=s; while(p+8<=e){uint z=U32(b,p);string t=T(b,p+4);if(z<8)break; d[t]=p;
      if(t=="mdia"||t=="minf"||t=="stbl")Find(b,p+8,(int)(p+z),d); p+=(int)z;}
  }
  // Canon counts the sound in 32 bits (6 h 12 min): correct the counters from the real size of the data
  static void FixAudio(byte[] m,long data,StringBuilder log){
    long video=0; Dictionary<string,int> a=null; uint ms=0; int p=8;
    while(p+8<=m.Length){uint z=U32(m,p);string t=T(m,p+4);if(z<8)break;
      if(t=="mvhd")ms=U32(m,p+20);
      if(t=="trak"){Dictionary<string,int> d=new Dictionary<string,int>();Find(m,p+8,(int)(p+z),d);
        if(d.ContainsKey("stsz")&&d.ContainsKey("stco")){int q=d["stsz"];uint n=U32(m,q+16);
          if(U32(m,q+12)==0){for(uint i=0;i<n;i++)video+=U32(m,q+20+i*4);} else a=d;}}
      p+=(int)z;}
    if(a==null||!a.ContainsKey("stsc")||U32(m,a["stsc"]+12)!=2)return;
    uint v=U32(m,a["stsd"]+40); long fb=(v>>16)*((v&0xFFFF)/8); if(fb==0)return;
    long total=(data-video)/fb, old=U32(m,a["stsz"]+16), per=U32(m,a["stsc"]+20), last=total-(U32(m,a["stco"]+12)-1L)*per;
    if(total<=old||((total-old)*fb)%0x100000000L!=0||last<1||last>per||(data-video)%fb!=0)return;
    P32(m,a["stsz"]+16,(uint)total); P32(m,a["stts"]+16,(uint)total); P32(m,a["mdhd"]+24,(uint)total); P32(m,a["stsc"]+32,(uint)last);
    if(a.ContainsKey("tkhd"))P32(m,a["tkhd"]+28,(uint)((ulong)total*ms/U32(m,a["mdhd"]+20)));
    log.AppendLine("sound length corrected: "+old+" to "+total);
  }
  static int fill;
  static void Fill(byte[] b,int s,int e,long d){
    int p=s;
    while(p+8<=e){uint z=U32(b,p);string t=T(b,p+4);if(z==0)break;
      if(t=="trak"||t=="mdia"||t=="minf"||t=="stbl")Fill(b,p+8,(int)(p+z),d);
      else if(t=="co64"&&fill<tabs.Count){ulong[] a=tabs[fill++];for(int i=0;i<a.Length;i++)P64(b,p+16+i*8,(ulong)((long)a[i]+d));}
      p+=(int)z;}
  }
  public static string Run(string i,string o){
    StringBuilder log=new StringBuilder(); tabs.Clear(); wraps=0; fill=0;
    using(FileStream f=new FileStream(i,FileMode.Open,FileAccess.Read,FileShare.Read,1<<20)){
      long L=f.Length,p=0,md=-1,mh=0,me=0; byte[] ftyp=null,moov=null;
      while(p+8<=L){
        byte[] h=Rd(f,p,(int)Math.Min(16,L-p)); ulong z=U32(h,0); string t=T(h,4); int hl=8;
        // a second moov after the data: a repair in the camera that did not finish
        if(moov!=null&&md>=0&&t=="moov"){log.AppendLine("unfinished camera repair ignored");break;}
        if(z==1){z=((ulong)U32(h,8)<<32)|U32(h,12);hl=16;}
        long end=z==0?L:p+(long)z;
        if(t=="mdat"){
          // the stored size is modulo 4 GB: find where the data really ends
          if(hl==8&&z!=0){ long c=end; bool ok=false;
            for(;c<=L;c+=0x100000000L){ if(c==L){ok=true;break;} if(c+8<=L){byte[] q=Rd(f,c,8); uint qz=U32(q,0); if(Known(T(q,4))&&(qz==0||c+qz<=L)){ok=true;break;}} }
            if(!ok){c=L;log.AppendLine("mdat end not found, using end of file");}
            end=c; }
          if(md>=0)throw new Exception("more than one mdat"); md=p;mh=hl;me=end;
        } else { if(t=="moov"&&md>=0&&end<=L)throw new Exception("YA_ARREGLADO"); if(end>L)throw new Exception("atom "+t+" passes end of file");
          if(t=="ftyp")ftyp=Rd(f,p,(int)(end-p)); if(t=="moov")moov=Rd(f,p,(int)(end-p)); }
        log.AppendLine(t+" @"+p+" size "+(end-p)+(t=="mdat"?" (stored "+z+")":""));
        if(end<=p)throw new Exception("bad size"); p=end;
      }
      if(moov==null||md<0)throw new Exception("moov or mdat missing");
      if(ftyp==null)ftyp=new byte[0];
      FixAudio(moov,me-md-mh,log);
      byte[] body=Conv(moov,8,moov.Length); byte[] mv=new byte[body.Length+8]; P32(mv,0,(uint)mv.Length); Array.Copy(moov,4,mv,4,4); body.CopyTo(mv,8);
      long src=md+mh, len=me-src, dst=ftyp.Length+mv.Length+16;
      foreach(ulong[] a in tabs)foreach(ulong v in a)if((long)v<src||(long)v>=me)throw new Exception("chunk offset "+v+" outside the data");
      Fill(mv,8,mv.Length,dst-src); if(fill!=tabs.Count)throw new Exception("table mismatch");
      log.AppendLine("tables "+tabs.Count+", 4 GB wraps "+wraps);
      using(FileStream w=new FileStream(o,FileMode.CreateNew,FileAccess.Write,FileShare.None,1<<20)){
        w.Write(ftyp,0,ftyp.Length); w.Write(mv,0,mv.Length);
        byte[] h=new byte[16]; P32(h,0,1); h[4]=(byte)'m';h[5]=(byte)'d';h[6]=(byte)'a';h[7]=(byte)'t'; P64(h,8,(ulong)len+16); w.Write(h,0,16);
        byte[] buf=new byte[8<<20]; f.Position=src; long left=len;
        while(left>0){int r=f.Read(buf,0,(int)Math.Min(buf.Length,left));if(r<=0)throw new Exception("short copy");w.Write(buf,0,r);left-=r;}
        log.AppendLine("written "+w.Length+", expected "+(dst+len));
      }
    }
    return log.ToString();
  }
}
'@
$es=(Get-UICulture).TwoLetterISOLanguageName -eq 'es'
function L($en,$sp){ if($es){$sp}else{$en} }
$pick=-not $In
if($pick){
  Add-Type -AssemblyName System.Windows.Forms
  $d=New-Object System.Windows.Forms.OpenFileDialog
  $d.Title=(L 'Choose the video to repair' 'Elige el video que quieres arreglar'); $d.Filter='MOV|*.MOV'
  if($d.ShowDialog() -ne 'OK'){exit 0}
  $In=$d.FileName
  $s=New-Object System.Windows.Forms.SaveFileDialog
  $s.Title=(L 'Where to save the repaired video (on the computer, not on the card)' 'Donde guardo el video arreglado (en el ordenador, no en la tarjeta)'); $s.Filter='Video|*.MOV'
  $s.InitialDirectory=[Environment]::GetFolderPath('MyVideos'); $s.FileName=[IO.Path]::GetFileNameWithoutExtension($In)+(L '-fixed.MOV' '-arreglado.MOV')
  $s.OverwritePrompt=$false
  if($s.ShowDialog() -ne 'OK'){exit 0}
  $Out=$s.FileName
  Write-Host (L "Repairing $In" "Arreglando $In"); Write-Host (L 'This can take several minutes. Do not close this window.' 'Puede tardar varios minutos. No cierres esta ventana.')
}
if(-not $Out){$Out=[IO.Path]::ChangeExtension($In,$null).TrimEnd('.')+(L '-fixed.MOV' '-arreglado.MOV')}
$ok=$false
try{
  [MovFix]::Run((Resolve-Path -LiteralPath $In).Path,$ExecutionContext.SessionState.Path.GetUnresolvedProviderPathFromPSPath($Out)); $ok=$true
  'REPAIR_OK'; (L "DONE. The repaired video is at: $Out" "LISTO. El video arreglado esta en: $Out")
}catch{
  $m=$_.Exception.Message
  if($m -match 'YA_ARREGLADO'){L 'This video is already repaired. Nothing to do.' 'Este video ya esta arreglado. No hay que hacer nada.'}
  elseif($m -match 'exists'){L "A file with that name already exists: $Out. Choose another name." "Ya existe un archivo con ese nombre: $Out. Elige otro nombre."}
  else{"ERROR: $m"}
}
if($pick){Read-Host (L 'Press Enter to close' 'Pulsa Intro para cerrar')}
if(-not $ok){exit 1}
