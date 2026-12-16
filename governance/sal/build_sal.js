const pptxgen = require("pptxgenjs");
const fs = require("fs"), path = require("path");

// Data del SAL (YYYYMMDD): si aggiorna con copertina, Exec Summary e linea OGGI (R10).
const SAL_DATA = "20261216";
// Output: 1) argomento, 2) variabile SAL_OUT, 3) default governance/output/SAL_PCL127_<SAL_DATA>.pptx
const OUT = path.resolve(process.argv[2] || process.env.SAL_OUT ||
  path.join(__dirname, "..", "output", "SAL_PCL127_" + SAL_DATA + ".pptx"));

const pres = new pptxgen();
pres.layout = "LAYOUT_WIDE";
pres.author = "Team Accenture";
pres.title = "SAL ADI PCL-127";

const BLUE="0846B8", NAVY="002B7F", YELLOW="FFDD00", DGRAY="58595B", MGRAY="8A8C90",
      LGRAY="ECECEE", TINT="F5F7FB", WHITE="FFFFFF", INK="2B2B2E",
      GREEN="2E9E4F", AMBER="F5A623", RED="D0021B", GRAY="B4B6BA",
      AMBERBG="FFF6D6", AMBERINK="6B5600", AMBERTTL="8A6D00", GREENBG="E6F4EA", REDBG="FBE7E7",
      PURPLE="7B3FAE"; // Switch clienti progressivo
const PW=13.333, PH=7.5, M=0.55, CW=PW-2*M, F="Arial";

function header(slide,title,subtitle){
  slide.addText(title,{x:M,y:0.30,w:CW-1.2,h:0.55,margin:0,fontFace:F,fontSize:26,bold:true,color:BLUE,valign:"middle"});
  if(subtitle) slide.addText(subtitle.toUpperCase(),{x:M,y:0.86,w:CW-1.2,h:0.34,margin:0,fontFace:F,fontSize:12.5,bold:true,color:MGRAY,charSpacing:1,valign:"middle"});
  slide.addShape(pres.shapes.RECTANGLE,{x:M,y:1.28,w:CW,h:0.055,fill:{color:YELLOW},line:{type:"none"}});
}
function footer(slide,page){
  const fy=7.02;
  slide.addShape(pres.shapes.RECTANGLE,{x:0,y:fy,w:PW,h:PH-fy,fill:{color:YELLOW},line:{type:"none"}});
  slide.addText([{text:"Poste",options:{bold:true,color:NAVY}},{text:"italiane",options:{color:NAVY}}],
    {x:M,y:fy,w:2.2,h:PH-fy,margin:0,fontFace:F,fontSize:13,valign:"middle"});
  slide.addText("ADI PCL-127  ·  SAL Settimanale  ·  Confidenziale  ·  v1.0",
    {x:3.0,y:fy,w:7.3,h:PH-fy,margin:0,fontFace:F,fontSize:9.5,color:DGRAY,align:"center",valign:"middle"});
  slide.addShape(pres.shapes.RECTANGLE,{x:PW-0.95,y:fy,w:0.95,h:PH-fy,fill:{color:DGRAY},line:{type:"none"}});
  const pos=pres.slides.indexOf(slide)+1;
  slide.addText(String(pos>0?pos:page),{x:PW-0.95,y:fy,w:0.95,h:PH-fy,margin:0,fontFace:F,fontSize:12,bold:true,color:WHITE,align:"center",valign:"middle"});
}
function dot(slide,x,y,color,d){d=d||0.16;slide.addShape(pres.shapes.OVAL,{x:x,y:y,w:d,h:d,fill:{color:color},line:{type:"none"}});}
function progressBar(slide,x,y,w,pct,color){const h=0.14;
  slide.addShape(pres.shapes.ROUNDED_RECTANGLE,{x:x,y:y,w:w,h:h,rectRadius:0.07,fill:{color:LGRAY},line:{type:"none"}});
  if(pct>0)slide.addShape(pres.shapes.ROUNDED_RECTANGLE,{x:x,y:y,w:Math.max(w*pct/100,0.16),h:h,rectRadius:0.07,fill:{color:color},line:{type:"none"}});
}
const RAG={done:GREEN,prog:BLUE,green:GREEN,amber:AMBER,red:RED,plan:AMBER,todo:BLUE,none:GRAY,na:GRAY};

// riga uniforme deliverable generici: 3 chip HLD/SF/DP con stato
function deliverableChips(s, y, items){
  const n=items.length, gap=0.18, cw=(CW-(n-1)*gap)/n, h=0.62;
  const cmap={done:{bg:GREENBG,ln:GREEN,dot:GREEN,txt:"prodotto",tc:GREEN},
              todo:{bg:TINT,ln:BLUE,dot:BLUE,txt:"da fare",tc:BLUE},
              na:{bg:"F2F2F3",ln:GRAY,dot:GRAY,txt:"Non applicabile",tc:MGRAY}};
  items.forEach((it,i)=>{
    const x=M+i*(cw+gap), c=cmap[it.kind], label=it.txt||c.txt;
    s.addShape(pres.shapes.ROUNDED_RECTANGLE,{x:x,y:y,w:cw,h:h,rectRadius:0.07,fill:{color:c.bg},line:{color:c.ln,width:1,dashType:it.kind==="todo"?"dash":"solid"}});
    s.addText(it.name,{x:x+0.14,y:y+0.08,w:cw-0.24,h:0.26,margin:0,fontFace:F,fontSize:10.5,bold:true,color:NAVY,valign:"middle"});
    dot(s,x+0.14,y+0.37,c.dot,0.12);
    s.addText(label,{x:x+0.3,y:y+0.32,w:cw-0.4,h:0.22,margin:0,fontFace:F,fontSize:8.5,bold:true,color:c.tc,valign:"middle"});
  });
  return y+h;
}

// generic detail table: cols [key -> {x,w}], rows with fields
function detailTable(s, topY, cols, headers, rows, opts){
  opts=opts||{}; const hH=opts.hH||0.46, rH=opts.rH||0.6;
  s.addShape(pres.shapes.RECTANGLE,{x:M,y:topY,w:CW,h:hH,fill:{color:NAVY},line:{type:"none"}});
  headers.forEach(h=>{ s.addText(h.t,{x:cols[h.k].x+(h.pad||0.12),y:topY,w:cols[h.k].w-(h.pad||0.12),h:hH,margin:0,fontFace:F,fontSize:10.5,bold:true,color:WHITE,align:h.al||"left",valign:"middle"}); });
  let y=topY+hH;
  rows.forEach((r,i)=>{
    if(i%2===1) s.addShape(pres.shapes.RECTANGLE,{x:M,y:y,w:CW,h:rH,fill:{color:TINT},line:{type:"none"}});
    if(r.n!==undefined) s.addText(r.n,{x:cols.n.x+0.1,y:y,w:cols.n.w-0.12,h:rH,margin:0,fontFace:F,fontSize:12,bold:true,color:NAVY,valign:"middle"});
    if(r.name!==undefined) s.addText(r.name,{x:cols.name.x+0.12,y:y,w:cols.name.w-0.2,h:rH,margin:0,fontFace:F,fontSize:9.5,color:INK,valign:"middle"});
    if(cols.amb&&r.amb!==undefined) s.addText(r.amb,{x:cols.amb.x,y:y,w:cols.amb.w,h:rH,margin:0,fontFace:F,fontSize:9,color:DGRAY,align:"center",valign:"middle"});
    if(cols.owner&&r.owner!==undefined) s.addText(r.owner,{x:cols.owner.x+0.08,y:y,w:cols.owner.w-0.1,h:rH,margin:0,fontFace:F,fontSize:9,color:INK,valign:"middle"});
    if(cols.stato&&r.stato!==undefined){ dot(s,cols.stato.x+0.04,y+rH/2-0.065,RAG[r.rag]||GRAY,0.13);
      s.addText(r.stato,{x:cols.stato.x+0.24,y:y,w:cols.stato.w-0.24,h:rH,margin:0,fontFace:F,fontSize:8.5,color:INK,valign:"middle"}); }
    if(cols.det&&r.det!==undefined) s.addText(r.det,{x:cols.det.x+0.12,y:y,w:cols.det.w-0.18,h:rH,margin:0,fontFace:F,fontSize:8.5,color:INK,valign:"middle",lineSpacingMultiple:0.98});
    ["svil","coll","prod"].forEach(k=>{ if(cols[k]&&r[k]!==undefined){ let v=r[k],done=false,txt=v;
      if(typeof v==="object"){txt=v.t;done=!!v.done;}
      const muted=(txt==="\u2014"||/pianificare|schedulare|N\/A|fermo|da avviare|futura|da definire/i.test(txt));
      if(done){ s.addText([{text:"\u2713 ",options:{color:GREEN,bold:true}},{text:txt,options:{color:INK}}],{x:cols[k].x+0.1,y:y,w:cols[k].w-0.14,h:rH,margin:0,fontFace:F,fontSize:8.5,valign:"middle",lineSpacingMultiple:0.95}); }
      else s.addText(txt,{x:cols[k].x+0.1,y:y,w:cols[k].w-0.14,h:rH,margin:0,fontFace:F,fontSize:8.5,color:muted?MGRAY:INK,valign:"middle",lineSpacingMultiple:0.95}); } });
    if(cols.note&&r.note!==undefined) s.addText(r.note,{x:cols.note.x+0.1,y:y,w:cols.note.w-0.14,h:rH,margin:0,fontFace:F,fontSize:8,color:DGRAY,valign:"middle",lineSpacingMultiple:0.95});
    s.addShape(pres.shapes.LINE,{x:M,y:y+rH,w:CW,h:0,line:{color:LGRAY,width:0.75}});
    y+=rH;
  });
  return y;
}

// testata narrativa: 3 caselle (Questa settimana / Prossimo passo / Rischio)
function narrativeHeader(s, y, items, h){
  h=h||0.95; const gap=0.25, w=(CW-2*gap)/3;
  const tmap={now:{bg:TINT,acc:BLUE}, next:{bg:TINT,acc:BLUE}, risk:{bg:AMBERBG,acc:AMBERTTL}, crit:{bg:REDBG,acc:RED}};
  items.forEach((it,i)=>{
    const x=M+i*(w+gap), c=tmap[it.tone]||tmap.now;
    s.addShape(pres.shapes.ROUNDED_RECTANGLE,{x:x,y:y,w:w,h:h,rectRadius:0.06,fill:{color:c.bg},line:{type:"none"}});
    s.addShape(pres.shapes.RECTANGLE,{x:x,y:y,w:0.07,h:h,fill:{color:c.acc},line:{type:"none"}});
    s.addText(it.label,{x:x+0.2,y:y+0.09,w:w-0.32,h:0.22,margin:0,fontFace:F,fontSize:8.5,bold:true,color:c.acc,charSpacing:0.5,valign:"middle"});
    s.addText(it.text,{x:x+0.2,y:y+0.31,w:w-0.34,h:h-0.4,margin:0,fontFace:F,fontSize:9.5,color:INK,valign:"top",lineSpacingMultiple:1.0});
  });
  return y+h;
}

// ---- Gantt helper (timeline 30/06 -> 28/07, 28 giorni)
function drawGantt(s, gTop, rows, mils, rowH, axis){
  rowH=rowH||0.34;
  const labW=3.2, tX=M+labW+0.15, tW=PW-M-tX;
  const span=axis?axis.span:28, ppd=tW/span, X=d=>tX+d*ppd;
  const grid=axis?axis.grid:[["30/06",0],["03/07",3],["07/07",7],["10/07",10],["14/07",14],["17/07",17],["21/07",21],["24/07",24],["28/07",28]];
  const gridH=0.22+rows.length*rowH;
  grid.forEach(([lab,d])=>{
    s.addShape(pres.shapes.LINE,{x:X(d),y:gTop,w:0,h:gridH,line:{color:LGRAY,width:0.75}});
    s.addText(lab,{x:X(d)-0.45,y:gTop-0.26,w:0.9,h:0.22,margin:0,fontFace:F,fontSize:8,bold:true,color:MGRAY,align:"center",valign:"middle"});
  });
  (mils||[]).filter(m=>m.day!==undefined).forEach(m=> s.addShape(pres.shapes.LINE,{x:X(m.day),y:gTop,w:0,h:gridH,line:{color:m.rag,width:1,dashType:"dash"}}));
  let ry=gTop+0.22;
  rows.forEach((r,i)=>{
    if(i%2===1) s.addShape(pres.shapes.RECTANGLE,{x:M,y:ry-0.02,w:CW,h:rowH,fill:{color:TINT},line:{type:"none"}});
    s.addText(r.lab,{x:M+0.05,y:ry-0.02,w:labW,h:rowH,margin:0,fontFace:F,fontSize:8.5,bold:true,color:NAVY,valign:"middle"});
    r.seg.forEach(seg=>{ const a=seg[0],b=seg[1],c=seg[2],dash=seg[3]; const w=Math.max((b-a)*ppd,0.12);
      s.addShape(pres.shapes.ROUNDED_RECTANGLE,{x:X(a),y:ry+rowH/2-0.09,w:w,h:0.18,rectRadius:0.04,
        fill:dash?{type:"none"}:{color:c}, line:dash?{color:GRAY,width:1,dashType:"dash"}:{type:"none"}}); });
    ry+=rowH;
  });
  // legenda
  const lg=[["Sviluppo",BLUE],["Collaudo",AMBER],["Produzione",GREEN],["Switch clienti",PURPLE],["Da pianificare",GRAY]];
  let lgx=tX;
  lg.forEach(([t,c])=>{ s.addShape(pres.shapes.ROUNDED_RECTANGLE,{x:lgx,y:ry+0.06,w:0.28,h:0.15,rectRadius:0.04,fill:{color:c},line:{type:"none"}});
    s.addText(t,{x:lgx+0.34,y:ry+0.0,w:1.5,h:0.28,margin:0,fontFace:F,fontSize:8.5,color:DGRAY,valign:"middle"}); lgx+=1.7; });
  return ry+0.32;
}

// ---- cruscotto: (Gantt opz.) + Milestone + Prossime azioni + Change Request opz.
function cruscotto(id, sub, hasGantt, gRows, mils, imps, page, rowH, cr, seg, dep, gAxis, naH){
  const s=pres.addSlide(); s.background={color:WHITE};
  header(s,"Focus "+id, sub);
  let gb=1.72;
  if(hasGantt){
    s.addText("GANTT — timeline indicativa",{x:M,y:1.42,w:CW,h:0.24,margin:0,fontFace:F,fontSize:10.5,bold:true,color:BLUE,charSpacing:0.5,valign:"middle"});
    gb=drawGantt(s,1.95,gRows,mils,rowH,gAxis);
  }
  let y0=gb+0.06;
  if(dep&&dep.length){
    // ---- 50/50: MILESTONE (sx) + DIPENDENZE (dx)
    const Lw=CW/2-0.15, Rx=M+CW/2+0.15, Rw=CW/2-0.15;
    s.addText("MILESTONE",{x:M,y:y0,w:Lw,h:0.22,margin:0,fontFace:F,fontSize:10.5,bold:true,color:BLUE,charSpacing:0.5,valign:"middle"});
    s.addText("DIPENDENZE",{x:Rx,y:y0,w:Rw,h:0.22,margin:0,fontFace:F,fontSize:10.5,bold:true,color:BLUE,charSpacing:0.5,valign:"middle"});
    const rowTop=y0+0.26;
    // milestone (sx) verticali compatte
    let ly=rowTop;
    (mils||[]).forEach(m=>{
      s.addShape(pres.shapes.ROUNDED_RECTANGLE,{x:M,y:ly,w:Lw,h:0.36,rectRadius:0.06,fill:{color:TINT},line:{color:LGRAY,width:1}});
      s.addShape(pres.shapes.RECTANGLE,{x:M,y:ly,w:0.06,h:0.36,fill:{color:m.rag},line:{type:"none"}});
      s.addText([{text:m.d+"  ",options:{bold:true,color:NAVY,fontSize:11}},{text:m.desc,options:{color:INK,fontSize:8.5}}],{x:M+0.18,y:ly+0.02,w:Lw-0.28,h:0.32,margin:0,fontFace:F,valign:"middle",lineSpacingMultiple:0.9});
      ly+=0.42;
    });
    if(!mils||!mils.length){ s.addText("Da definire.",{x:M,y:ly,w:Lw,h:0.3,margin:0,fontFace:F,fontSize:9,italic:true,color:MGRAY}); ly+=0.34; }
    // dipendenze (dx) tabella compatta
    const dNa={x:Rx+0.05,w:2.45}, dOw={x:Rx+2.5,w:1.15}, dCr={x:Rx+3.65,w:1.0}, dSt={x:Rx+4.65,w:Rw-4.7}, dhH=0.28;
    let ry2=rowTop;
    s.addShape(pres.shapes.RECTANGLE,{x:Rx,y:ry2,w:Rw,h:dhH,fill:{color:NAVY},line:{type:"none"}});
    s.addText("Dipendenza",{x:dNa.x,y:ry2,w:dNa.w,h:dhH,margin:0,fontFace:F,fontSize:8.5,bold:true,color:WHITE,valign:"middle"});
    s.addText("Owner",{x:dOw.x,y:ry2,w:dOw.w,h:dhH,margin:0,fontFace:F,fontSize:8.5,bold:true,color:WHITE,valign:"middle"});
    s.addText("Criticità",{x:dCr.x,y:ry2,w:dCr.w,h:dhH,margin:0,fontFace:F,fontSize:8.5,bold:true,color:WHITE,valign:"middle"});
    s.addText("Stato",{x:dSt.x,y:ry2,w:dSt.w,h:dhH,margin:0,fontFace:F,fontSize:8.5,bold:true,color:WHITE,valign:"middle"});
    ry2+=dhH; const drh=0.62;
    dep.forEach((it,i)=>{
      if(i%2===1) s.addShape(pres.shapes.RECTANGLE,{x:Rx,y:ry2,w:Rw,h:drh,fill:{color:TINT},line:{type:"none"}});
      s.addText([{text:"DIP"+(i+1)+" · ",options:{bold:true,color:NAVY}},{text:it.voce,options:{color:INK}}],{x:dNa.x,y:ry2,w:dNa.w-0.05,h:drh,margin:0,fontFace:F,fontSize:8,valign:"middle",lineSpacingMultiple:0.85});
      s.addText(it.owner,{x:dOw.x,y:ry2,w:dOw.w-0.05,h:drh,margin:0,fontFace:F,fontSize:8,bold:true,color:NAVY,valign:"middle",lineSpacingMultiple:0.85});
      s.addText(it.crit||"da definire",{x:dCr.x,y:ry2,w:dCr.w-0.05,h:drh,margin:0,fontFace:F,fontSize:8,color:(it.crit?INK:MGRAY),valign:"middle"});
      s.addText(it.stato||"da definire",{x:dSt.x,y:ry2,w:dSt.w-0.05,h:drh,margin:0,fontFace:F,fontSize:8,color:(it.stato?INK:MGRAY),valign:"middle",lineSpacingMultiple:0.85});
      s.addShape(pres.shapes.LINE,{x:Rx,y:ry2+drh,w:Rw,h:0,line:{color:LGRAY,width:0.75}});
      ry2+=drh;
    });
    y0=Math.max(ly,ry2)+0.1;
  } else {
    // MILESTONE a tutta larghezza (orizzontale)
    s.addText("MILESTONE",{x:M,y:y0,w:CW,h:0.22,margin:0,fontFace:F,fontSize:10.5,bold:true,color:BLUE,charSpacing:0.5,valign:"middle"}); y0+=0.28;
    if(mils&&mils.length){
      const cw=Math.min(3.7,CW/Math.max(mils.length,1)-0.16);
      mils.forEach((m,i)=>{ const mx=M+i*(cw+0.16);
        s.addShape(pres.shapes.ROUNDED_RECTANGLE,{x:mx,y:y0,w:cw,h:0.40,rectRadius:0.06,fill:{color:TINT},line:{color:LGRAY,width:1}});
        s.addShape(pres.shapes.RECTANGLE,{x:mx,y:y0,w:0.06,h:0.40,fill:{color:m.rag},line:{type:"none"}});
        s.addText([{text:m.d+"  ",options:{bold:true,color:NAVY,fontSize:12}},{text:m.desc,options:{color:INK,fontSize:8.5}}],
          {x:mx+0.18,y:y0+0.02,w:cw-0.28,h:0.38,margin:0,fontFace:F,valign:"middle",lineSpacingMultiple:0.9}); });
      y0+=0.40+0.10;
    } else { s.addText("Nessuna milestone con data: da definire in fase di pianificazione.",{x:M,y:y0,w:CW,h:0.28,margin:0,fontFace:F,fontSize:9.5,italic:true,color:MGRAY,valign:"middle"}); y0+=0.3; }
  }
  // PROSSIME AZIONI
  s.addText("PROSSIME AZIONI",{x:M,y:y0,w:CW,h:0.22,margin:0,fontFace:F,fontSize:10.5,bold:true,color:BLUE,charSpacing:0.5,valign:"middle"}); y0+=0.28;
  const cV={x:M+0.35,w:4.9}, cO={x:M+5.45,w:2.0}, cI={x:M+7.65,w:PW-M-(M+7.65)};
  const hH=0.32;
  s.addShape(pres.shapes.RECTANGLE,{x:M,y:y0,w:CW,h:hH,fill:{color:NAVY},line:{type:"none"}});
  s.addText("Prossima azione",{x:cV.x,y:y0,w:cV.w,h:hH,margin:0,fontFace:F,fontSize:9.5,bold:true,color:WHITE,valign:"middle"});
  s.addText("Owner",{x:cO.x,y:y0,w:cO.w,h:hH,margin:0,fontFace:F,fontSize:9.5,bold:true,color:WHITE,valign:"middle"});
  s.addText("Cosa impatta",{x:cI.x,y:y0,w:cI.w,h:hH,margin:0,fontFace:F,fontSize:9.5,bold:true,color:WHITE,valign:"middle"});
  y0+=hH; const rh=naH||0.4;
  imps.forEach((it,i)=>{
    if(i%2===1) s.addShape(pres.shapes.RECTANGLE,{x:M,y:y0,w:CW,h:rh,fill:{color:TINT},line:{type:"none"}});
    dot(s,M+0.08,y0+rh/2-0.08,it.rag,0.15);
    s.addText([{text:"NA"+(it.n||(i+1))+" · ",options:{bold:true,color:NAVY}},{text:it.voce,options:{color:INK}}],{x:cV.x,y:y0,w:cV.w-0.1,h:rh,margin:0,fontFace:F,fontSize:9,valign:"middle",lineSpacingMultiple:0.9});
    s.addText(it.owner,{x:cO.x,y:y0,w:cO.w-0.1,h:rh,margin:0,fontFace:F,fontSize:9,bold:true,color:NAVY,valign:"middle"});
    s.addText(it.impatto,{x:cI.x,y:y0,w:cI.w-0.12,h:rh,margin:0,fontFace:F,fontSize:9,color:INK,valign:"middle",lineSpacingMultiple:0.9});
    s.addShape(pres.shapes.LINE,{x:M,y:y0+rh,w:CW,h:0,line:{color:LGRAY,width:0.75}});
    y0+=rh;
  });
  // CHANGE REQUEST (tabellina: voce + deliverable in linea per riga)
  if(cr){
    y0+=0.08;
    s.addText("CHANGE REQUEST",{x:M,y:y0,w:CW,h:0.22,margin:0,fontFace:F,fontSize:10.5,bold:true,color:BLUE,charSpacing:0.5,valign:"middle"}); y0+=0.26;
    const nX={x:M+0.1,w:5.2}, hX={x:M+5.5,w:1.9}, spX={x:M+7.5,w:2.2}, teX={x:M+9.8,w:PW-M-(M+9.8)}, ch=0.28;
    s.addShape(pres.shapes.RECTANGLE,{x:M,y:y0,w:CW,h:ch,fill:{color:NAVY},line:{type:"none"}});
    s.addText("Change Request",{x:nX.x,y:y0,w:nX.w,h:ch,margin:0,fontFace:F,fontSize:9,bold:true,color:WHITE,valign:"middle"});
    s.addText("HLD",{x:hX.x,y:y0,w:hX.w,h:ch,margin:0,fontFace:F,fontSize:9,bold:true,color:WHITE,valign:"middle"});
    s.addText("Spec. Funzionale",{x:spX.x,y:y0,w:spX.w,h:ch,margin:0,fontFace:F,fontSize:9,bold:true,color:WHITE,valign:"middle"});
    s.addText("Test List",{x:teX.x,y:y0,w:teX.w,h:ch,margin:0,fontFace:F,fontSize:9,bold:true,color:WHITE,valign:"middle"});
    y0+=ch; const crh=0.32, smap={done:{c:GREEN,t:"prodotto"},prog:{c:AMBER,t:"in corso"},todo:{c:BLUE,t:"da fare"},na:{c:GRAY,t:"N/A"}};
    cr.rows.forEach((r,i)=>{
      if(i%2===1) s.addShape(pres.shapes.RECTANGLE,{x:M,y:y0,w:CW,h:crh,fill:{color:TINT},line:{type:"none"}});
      s.addText(r.name,{x:nX.x,y:y0,w:nX.w-0.1,h:crh,margin:0,fontFace:F,fontSize:8.5,bold:true,color:NAVY,valign:"middle",lineSpacingMultiple:0.9});
      [["hld",hX],["spec",spX],["test",teX]].forEach(([k,col])=>{ const st=smap[r[k]];
        dot(s,col.x+0.02,y0+crh/2-0.06,st.c,0.11);
        s.addText(st.t,{x:col.x+0.2,y:y0,w:col.w-0.24,h:crh,margin:0,fontFace:F,fontSize:8.5,color:st.c===GRAY?MGRAY:INK,valign:"middle"}); });
      s.addShape(pres.shapes.LINE,{x:M,y:y0+crh,w:CW,h:0,line:{color:LGRAY,width:0.75}});
      y0+=crh;
    });
  }
  // SEGNALAZIONI PENDING (compatte)
  if(seg){
    y0+=0.08;
    s.addText("SEGNALAZIONI PENDING",{x:M,y:y0,w:CW,h:0.22,margin:0,fontFace:F,fontSize:10.5,bold:true,color:BLUE,charSpacing:0.5,valign:"middle"}); y0+=0.26;
    const gV={x:M+0.35,w:3.2}, gS={x:M+3.65,w:1.15}, gN={x:M+4.9,w:3.35}, gD={x:M+8.35,w:1.5}, gC={x:M+9.95,w:PW-M-(M+9.95)}, ghH=0.26;
    s.addShape(pres.shapes.RECTANGLE,{x:M,y:y0,w:CW,h:ghH,fill:{color:NAVY},line:{type:"none"}});
    s.addText("Segnalazione",{x:gV.x,y:y0,w:gV.w,h:ghH,margin:0,fontFace:F,fontSize:8.5,bold:true,color:WHITE,valign:"middle"});
    s.addText("Segnalatore",{x:gS.x,y:y0,w:gS.w,h:ghH,margin:0,fontFace:F,fontSize:8.5,bold:true,color:WHITE,valign:"middle"});
    s.addText("Stato / Note",{x:gN.x,y:y0,w:gN.w,h:ghH,margin:0,fontFace:F,fontSize:8.5,bold:true,color:WHITE,valign:"middle"});
    s.addText("Data prev. ris.",{x:gD.x,y:y0,w:gD.w,h:ghH,margin:0,fontFace:F,fontSize:8.5,bold:true,color:WHITE,valign:"middle"});
    s.addText("Criticità",{x:gC.x,y:y0,w:gC.w,h:ghH,margin:0,fontFace:F,fontSize:8.5,bold:true,color:WHITE,valign:"middle"});
    y0+=ghH; const grh=0.28;
    seg.forEach((it,i)=>{
      if(i%2===1) s.addShape(pres.shapes.RECTANGLE,{x:M,y:y0,w:CW,h:grh,fill:{color:TINT},line:{type:"none"}});
      dot(s,M+0.08,y0+grh/2-0.06,it.rag||AMBER,0.12);
      s.addText(it.voce,{x:gV.x,y:y0,w:gV.w-0.1,h:grh,margin:0,fontFace:F,fontSize:8,color:INK,valign:"middle",lineSpacingMultiple:0.85});
      s.addText(it.seg,{x:gS.x,y:y0,w:gS.w-0.1,h:grh,margin:0,fontFace:F,fontSize:8,bold:true,color:NAVY,valign:"middle"});
      s.addText(it.note,{x:gN.x,y:y0,w:gN.w-0.1,h:grh,margin:0,fontFace:F,fontSize:8,color:INK,valign:"middle",lineSpacingMultiple:0.85});
      s.addText(it.data||"da definire",{x:gD.x,y:y0,w:gD.w-0.1,h:grh,margin:0,fontFace:F,fontSize:8,color:(it.data?INK:MGRAY),valign:"middle"});
      s.addText(it.crit||"da definire",{x:gC.x,y:y0,w:gC.w-0.1,h:grh,margin:0,fontFace:F,fontSize:8,color:(it.crit?INK:MGRAY),valign:"middle"});
      s.addShape(pres.shapes.LINE,{x:M,y:y0+grh,w:CW,h:0,line:{color:LGRAY,width:0.75}});
      y0+=grh;
    });
  }
  footer(s,page);
}
function focusCols(){
  return {name:{x:M,w:3.25},owner:{x:3.85,w:1.2},stato:{x:5.1,w:1.55},svil:{x:6.7,w:1.4},coll:{x:8.15,w:1.55},prod:{x:9.75,w:1.55},note:{x:11.35,w:PW-M-11.35}};
}
const focusHeaders=[{k:"name",t:"Workstream"},{k:"owner",t:"Owner",pad:0.08},{k:"stato",t:"Fase in corso",pad:0.04},{k:"svil",t:"Sviluppo",pad:0.1},{k:"coll",t:"Collaudo",pad:0.1},{k:"prod",t:"Produzione",pad:0.1},{k:"note",t:"Note",pad:0.1}];
function relLine(s,ref,rel){
  s.addShape(pres.shapes.ROUNDED_RECTANGLE,{x:M,y:1.34,w:CW,h:0.46,rectRadius:0.06,fill:{color:TINT},line:{color:LGRAY,width:1}});
  s.addShape(pres.shapes.RECTANGLE,{x:M,y:1.34,w:0.08,h:0.46,fill:{color:NAVY},line:{type:"none"}});
  s.addText([{text:"Referenti  ",options:{bold:true,color:BLUE,fontSize:12}},{text:ref+"        ",options:{color:INK,fontSize:12}},
             {text:"Go live  ",options:{bold:true,color:BLUE,fontSize:12}},{text:rel,options:{bold:true,color:NAVY,fontSize:12}}],
    {x:M+0.24,y:1.34,w:CW-0.4,h:0.46,margin:0,fontFace:F,valign:"middle"});
}
function focusDetail(id, sub, ref, rel, chips, rows, page, opts){
  opts=opts||{};
  const s=pres.addSlide(); s.background={color:WHITE};
  header(s,"Focus "+id, sub);
  relLine(s,ref,rel);
  const yc=deliverableChips(s,1.94,chips);
  s.addText("WORKSTREAM",{x:M,y:yc+0.12,w:CW,h:0.24,margin:0,fontFace:F,fontSize:10.5,bold:true,color:BLUE,charSpacing:0.5,valign:"middle"});
  s.addText("Legenda fasi: la colonna Fase indica dove si trova ora il workstream. \u2713 verde = fase completata.",{x:M,y:yc+0.36,w:CW,h:0.22,margin:0,fontFace:F,fontSize:8,italic:true,color:MGRAY,valign:"middle"});
  detailTable(s,yc+0.62,focusCols(),focusHeaders,rows,{hH:0.4,rH:opts.rH||0.52});
  footer(s,page);
}

// ---- Macro timeline di programma (giu -> dic)
function macroTimeline(page){
  const s=pres.addSlide(); s.background={color:WHITE};
  header(s,"Macro Timeline","Roadmap di programma giugno 2026 \u2192 gennaio 2027 \u2014 vista macro (indicativa)");
  const labW=3.2, tX=M+labW+0.15, tW=PW-M-tX, months=["Giu","Lug","Ago","Set","Ott","Nov","Dic","Gen"], nM=8, uw=tW/nM, X=m=>tX+m*uw;
  const rows=[
    {lab:"138972 · Gestione unificata preadvising",phases:[[0,0.5,NAVY],[0.5,2.2,BLUE],[2.2,4+21/31,AMBER],[4+21/31,6+16/31,"FBD98E",true]],prod:[1.07,1.26,3.30,3.73,4+24/31],golive:{m:6+16/31,d:"progr."},note:{m:6+16/31,t:"dal 21/10 doc. InvioEasy · verifiche"}},
    {lab:"144208 · Preadvising Fase 2 (file PDB)",phases:[[0.3,1.0,NAVY],[1.0,1.5,BLUE],[1.5,4.58,AMBER],[4.8,4.97,PURPLE]],prod:[4+24/31],golive:{m:4.97,d:"X10"}},
    {lab:"138975 · Comunicazione esiti + portali",phases:[[1.5,2.4,NAVY],[2.4,5.8,BLUE],[5.8,7.3,AMBER]],prod:[4+25/31],golive:{m:7.4,d:"gen 27"}},
    {lab:"144216 · Customer Journey preavviso",phases:[[1.5,2.4,NAVY],[2.4,5.8,BLUE],[5.8,7.3,AMBER]],prod:[],golive:{m:7.4,d:"gen 27"}}
  ];
  const gTop=2.0, rowH=0.82, gridH=0.28+rows.length*rowH;
  for(let i=0;i<=nM;i++){ s.addShape(pres.shapes.LINE,{x:X(i),y:gTop,w:0,h:gridH,line:{color:LGRAY,width:0.75}}); }
  months.forEach((mm,i)=> s.addText(mm,{x:X(i),y:gTop-0.3,w:uw,h:0.24,margin:0,fontFace:F,fontSize:9,bold:true,color:MGRAY,align:"center",valign:"middle"}));
  let ry=gTop+0.28;
  rows.forEach((r,i)=>{
    if(i%2===1) s.addShape(pres.shapes.RECTANGLE,{x:M,y:ry-0.02,w:CW,h:rowH,fill:{color:TINT},line:{type:"none"}});
    s.addText(r.lab,{x:M+0.05,y:ry-0.02,w:labW,h:rowH,margin:0,fontFace:F,fontSize:9,bold:true,color:NAVY,valign:"middle"});
    const barY=ry+0.28, bh=0.3;
    r.phases.forEach(p=>{ const x1=X(p[0]),x2=X(p[1]);
      s.addShape(pres.shapes.ROUNDED_RECTANGLE,{x:x1,y:barY,w:Math.max(x2-x1,0.1),h:bh,rectRadius:0.04,fill:{color:p[2]},line:p[3]?{color:AMBER,width:1,dashType:"dash"}:{type:"none"}}); });
    if(r.note) s.addText(r.note.t,{x:X(r.note.m)+0.2,y:barY,w:2.2,h:bh,margin:0,fontFace:F,fontSize:8,italic:true,color:DGRAY,valign:"middle"});
    r.prod.forEach(m=>{ s.addShape(pres.shapes.OVAL,{x:X(m)-0.06,y:barY+bh+0.03,w:0.12,h:0.12,fill:{color:GREEN},line:{type:"none"}}); });
    // GO LIVE marker (evidente)
    const gx=X(r.golive.m);
    s.addShape(pres.shapes.LINE,{x:gx,y:ry+0.06,w:0,h:rowH-0.12,line:{color:GREEN,width:1.25,dashType:"dash"}});
    s.addShape(pres.shapes.RECTANGLE,{x:gx-0.09,y:barY+bh/2-0.09,w:0.18,h:0.18,fill:{color:GREEN},line:{color:WHITE,width:1.5},rotate:45});
    ry+=rowH;
  });
  const ry0=gTop+0.28;
  // linea OGGI (02/07/2026)
  const today={m:6+16/31,d:"16/12"}, tx=X(today.m);
  s.addShape(pres.shapes.LINE,{x:tx,y:gTop-0.02,w:0,h:gridH+0.04,line:{color:MGRAY,width:1.75}});
  s.addShape(pres.shapes.ROUNDED_RECTANGLE,{x:tx-0.5,y:gTop-0.58,w:1.0,h:0.26,rectRadius:0.05,fill:{color:MGRAY},line:{type:"none"}});
  s.addText("OGGI "+today.d,{x:tx-0.5,y:gTop-0.58,w:1.0,h:0.26,margin:0,fontFace:F,fontSize:8.5,bold:true,color:WHITE,align:"center",valign:"middle"});
  rows.forEach((r,i)=>{ const ry=ry0+i*rowH, gx=X(r.golive.m);
    s.addShape(pres.shapes.ROUNDED_RECTANGLE,{x:gx-0.62,y:ry+0.02,w:1.24,h:0.24,rectRadius:0.05,fill:{color:YELLOW},line:{type:"none"}});
    s.addText([{text:"GO LIVE ",options:{bold:true,color:NAVY}},{text:r.golive.d,options:{bold:true,color:NAVY}}],{x:gx-0.62,y:ry+0.02,w:1.24,h:0.24,margin:0,fontFace:F,fontSize:8.5,align:"center",valign:"middle"});
  });
  // legenda
  const lg=[["Analisi",NAVY,"bar"],["Sviluppo",BLUE,"bar"],["Collaudo",AMBER,"bar"],["Switch clienti",PURPLE,"bar"],["Rilascio in prod",GREEN,"tri"],["Go live",GREEN,"dia"]];
  let lgx=tX;
  lg.forEach(([t,c,k])=>{
    if(k==="bar") s.addShape(pres.shapes.ROUNDED_RECTANGLE,{x:lgx,y:ry+0.14,w:0.3,h:0.16,rectRadius:0.04,fill:{color:c},line:{type:"none"}});
    else if(k==="tri") s.addShape(pres.shapes.OVAL,{x:lgx+0.07,y:ry+0.15,w:0.14,h:0.14,fill:{color:c},line:{type:"none"}});
    else s.addShape(pres.shapes.RECTANGLE,{x:lgx+0.05,y:ry+0.15,w:0.16,h:0.16,fill:{color:c},line:{color:WHITE,width:1},rotate:45});
    s.addText(t,{x:lgx+0.38,y:ry+0.08,w:1.2,h:0.28,margin:0,fontFace:F,fontSize:9,color:DGRAY,valign:"middle"}); lgx+=1.6;
  });
  s.addText("Fasi macro indicative, da consolidare con PCLS. 138972 go live progressivo per singolo stream (98%). 138975 e 144216 RISCHEDULATE: go live spostato a gennaio 2027 per blocco Collection BE (ttREPO). Iniziative chiuse (144213, 146055) in ultima pagina.",
    {x:M,y:ry+0.5,w:CW,h:0.3,margin:0,fontFace:F,fontSize:8.5,italic:true,color:MGRAY,valign:"middle"});
  footer(s,page);
}

// ===== 1 COVER
(function(){
  const s=pres.addSlide(); s.background={color:WHITE};
  s.addShape(pres.shapes.RECTANGLE,{x:0,y:0,w:0.55,h:0.42,fill:{color:"7BA0D6"},line:{type:"none"}});
  s.addText("SAL — ADI PCL-127",{x:M,y:2.55,w:10.5,h:0.9,margin:0,fontFace:F,fontSize:40,bold:true,italic:true,color:BLUE,valign:"middle"});
  s.addShape(pres.shapes.RECTANGLE,{x:M,y:3.55,w:CW,h:0.06,fill:{color:YELLOW},line:{type:"none"}});
  s.addShape(pres.shapes.RECTANGLE,{x:PW-0.9,y:3.53,w:0.35,h:0.10,fill:{color:DGRAY},line:{type:"none"}});
  s.addText("RTI",{x:M,y:3.85,w:8,h:0.4,margin:0,fontFace:F,fontSize:15,bold:true,color:NAVY,charSpacing:1,valign:"middle"});
  s.addText("Digital Evolution · Preadvising · Filone PCL-127",{x:M,y:4.25,w:9,h:0.35,margin:0,fontFace:F,fontSize:12,color:MGRAY,valign:"middle"});
  s.addText([{text:"16 Dicembre 2026\n",options:{bold:true,fontSize:16,color:DGRAY}},
             {text:"Aggiornamento al 16/12/2026 \u00b7 settimana 10/12 \u2192 16/12",options:{fontSize:11,color:MGRAY}}],
    {x:PW-M-5.2,y:5.7,w:5.2,h:0.8,margin:0,fontFace:F,align:"right",valign:"middle",lineSpacingMultiple:1.1});
  s.addShape(pres.shapes.RECTANGLE,{x:0,y:6.95,w:PW,h:0.55,fill:{color:YELLOW},line:{type:"none"}});
  s.addText([{text:"Poste",options:{bold:true,color:NAVY}},{text:"italiane",options:{color:NAVY}}],
    {x:M,y:6.95,w:3,h:0.55,margin:0,fontFace:F,fontSize:16,valign:"middle"});
})();

// ===== 2 MACRO TIMELINE: tolta dal deck dal SAL 16/12 su richiesta di Diego (da rivedere). Per rimetterla: macroTimeline(2);
// macroTimeline(2);

// ===== 3 EXECUTIVE SUMMARY
(function(){
  const s=pres.addSlide(); s.background={color:WHITE};
  header(s,"Executive Summary","Stato iniziative ADI PCL-127 \u2014 aggiornamento al 16/12/2026");
  const leg=[["On track",GREEN],["A rischio",AMBER],["Critico",RED],["Non avviato",GRAY]];
  let lx=PW-M-4.9;
  leg.forEach(([lab,col])=>{ dot(s,lx,0.42,col,0.13);
    s.addText(lab,{x:lx+0.18,y:0.30,w:1.05,h:0.36,margin:0,fontFace:F,fontSize:9.5,color:DGRAY,valign:"middle"}); lx+=1.22; });
  const cX={ini:M,stato:4.55,avanz:5.95,high:7.95}, cW={ini:3.9,stato:1.4,avanz:1.8,high:PW-M-7.95};
  const topY=1.5,hH=0.42,rH=0.82;
  s.addShape(pres.shapes.RECTANGLE,{x:M,y:topY,w:CW,h:hH,fill:{color:NAVY},line:{type:"none"}});
  [["Iniziativa",cX.ini,cW.ini,"left",0.12],["Stato",cX.stato,cW.stato,"center",0],
   ["Avanzamento",cX.avanz,cW.avanz,"center",0],["Highlight della settimana",cX.high,cW.high,"left",0.12]].forEach(([t,x,w,al,pad])=>{
    s.addText(t,{x:x+pad,y:topY,w:w-pad,h:hH,margin:0,fontFace:F,fontSize:11,bold:true,color:WHITE,align:al,valign:"middle"}); });
  const rows=[
    {id:"138972",nm:"Gestione unificata preadvising clienti",rag:AMBER,pct:98,pc:AMBER,hi:["CR InvioEasy: test conclusi \u2014 documentazione di fine test in preparazione"]},
    {id:"144208",nm:"Preadvising Fase 2 \u2014 acquisizione file PDB",rag:GREEN,pct:100,pc:GREEN,hi:["In produzione dal 24/10",{t:"In attesa 138972",nw:1}]},
    {id:"138975",nm:"Comunicazione esiti preadvising al cliente + portali",rag:RED,pct:40,pc:RED,hi:[{t:"In attesa inizio collaudo integrato",nw:1},"File esiti: verifiche ed interventi in prod in corso"]},
    {id:"144216",nm:"Customer Journey preavviso (NFEA/PIX)",rag:RED,pct:90,pc:RED,hi:[{t:"Test integrati conclusi: in attesa di collaudo",nw:1}]}
  ];
  let y=topY+hH;
  rows.forEach((r,i)=>{
    if(i%2===1) s.addShape(pres.shapes.RECTANGLE,{x:M,y:y,w:CW,h:rH,fill:{color:TINT},line:{type:"none"}});
    s.addText([{text:r.id+"\n",options:{bold:true,color:NAVY,fontSize:12}},{text:r.nm,options:{color:INK,fontSize:9.5}}],
      {x:cX.ini+0.12,y:y,w:cW.ini-0.2,h:rH,margin:0,fontFace:F,valign:"middle",lineSpacingMultiple:0.95});
    dot(s,cX.stato+cW.stato/2-0.08,y+rH/2-0.08,r.rag);
    progressBar(s,cX.avanz+0.15,y+rH/2-0.02,cW.avanz-0.9,r.pct,r.pc);
    s.addText(r.pct+"%",{x:cX.avanz+cW.avanz-0.6,y:y,w:0.6,h:rH,margin:0,fontFace:F,fontSize:10,bold:true,color:DGRAY,valign:"middle"});
    if(Array.isArray(r.hi)){
      const fs=r.hi.length>=4?8:9;
      const runs=r.hi.map((p,idx)=>{ const nw=(typeof p==="object"), t=nw?p.t:p; return {text:"\u2022 "+t+(idx<r.hi.length-1?"\n":""),options:{color:nw?BLUE:INK,bold:nw,fontSize:fs}}; });
      s.addText(runs,{x:cX.high+0.12,y:y,w:cW.high-0.2,h:rH,margin:0,fontFace:F,valign:"middle",lineSpacingMultiple:0.95});
    } else s.addText(r.hi,{x:cX.high+0.12,y:y,w:cW.high-0.2,h:rH,margin:0,fontFace:F,fontSize:9.5,color:INK,valign:"middle",lineSpacingMultiple:0.98});
    s.addShape(pres.shapes.LINE,{x:M,y:y+rH,w:CW,h:0,line:{color:LGRAY,width:0.75}});
    y+=rH;
  });
  s.addText("Avanzamenti % e RAG rappresentativi, da consolidare con PCLS. 138975 e 144216 rischedulate: go live a gennaio 2027 (uscita da release X10) per blocco Collection BE ttREPO. Dati al 16/12. In grassetto blu gli avanzamenti della settimana. Iniziative chiuse (144213, 146055) in ultima pagina.",
    {x:M,y:y+0.12,w:CW,h:0.3,margin:0,fontFace:F,fontSize:9,italic:true,color:MGRAY,valign:"middle"});
  footer(s,3);
})();

const chipsFull=[{name:"HLD",kind:"done"},{name:"Spec. Funzionale",kind:"done"},{name:"Doc. Progettuale",kind:"done"},{name:"Test List",kind:"done"},{name:"Scheda sicurezza",kind:"done",txt:"fatta"}];
const chipsHLD=[{name:"HLD",kind:"done"},{name:"Spec. Funzionale",kind:"todo",txt:"da fare"},{name:"Doc. Progettuale",kind:"todo",txt:"da fare"},{name:"Test List",kind:"todo",txt:"da fare"},{name:"Scheda sicurezza",kind:"todo",txt:"da fare"}];
const chips208=[{name:"HLD",kind:"done"},{name:"Spec. Funzionale",kind:"done"},{name:"Doc. Progettuale",kind:"done"},{name:"Test List",kind:"done"},{name:"Scheda sicurezza",kind:"todo",txt:"da fare"}];
const chips216=[{name:"HLD",kind:"done"},{name:"Spec. Funzionale",kind:"todo",txt:"da fare"},{name:"Doc. Progettuale",kind:"na"},{name:"Test List",kind:"todo",txt:"da fare"},{name:"Scheda sicurezza",kind:"todo",txt:"da fare"}];

// ---- slide dedicata Segnalazioni Pending
function segnalazioniSlide(id, sub, seg, page){
  const s=pres.addSlide(); s.background={color:WHITE};
  header(s,"Focus "+id, sub);
  s.addText("SEGNALAZIONI PENDING",{x:M,y:1.45,w:CW,h:0.26,margin:0,fontFace:F,fontSize:11,bold:true,color:BLUE,charSpacing:0.5,valign:"middle"});
  const gV={x:M+0.4,w:5.2}, gS={x:M+5.8,w:1.8}, gN={x:M+7.8,w:PW-M-(M+7.8)}, ghH=0.42;
  let y0=1.8;
  s.addShape(pres.shapes.RECTANGLE,{x:M,y:y0,w:CW,h:ghH,fill:{color:NAVY},line:{type:"none"}});
  s.addText("Segnalazione",{x:gV.x,y:y0,w:gV.w,h:ghH,margin:0,fontFace:F,fontSize:10,bold:true,color:WHITE,valign:"middle"});
  s.addText("Segnalatore",{x:gS.x,y:y0,w:gS.w,h:ghH,margin:0,fontFace:F,fontSize:10,bold:true,color:WHITE,valign:"middle"});
  s.addText("Stato / Note",{x:gN.x,y:y0,w:gN.w,h:ghH,margin:0,fontFace:F,fontSize:10,bold:true,color:WHITE,valign:"middle"});
  y0+=ghH; const grh=0.72;
  seg.forEach((it,i)=>{
    if(i%2===1) s.addShape(pres.shapes.RECTANGLE,{x:M,y:y0,w:CW,h:grh,fill:{color:TINT},line:{type:"none"}});
    dot(s,M+0.1,y0+grh/2-0.08,it.rag||AMBER,0.15);
    s.addText(it.voce,{x:gV.x,y:y0,w:gV.w-0.1,h:grh,margin:0,fontFace:F,fontSize:9.5,color:INK,valign:"middle",lineSpacingMultiple:0.95});
    s.addText(it.seg,{x:gS.x,y:y0,w:gS.w-0.1,h:grh,margin:0,fontFace:F,fontSize:9.5,bold:true,color:NAVY,valign:"middle"});
    s.addText(it.note,{x:gN.x,y:y0,w:gN.w-0.12,h:grh,margin:0,fontFace:F,fontSize:9.5,color:INK,valign:"middle",lineSpacingMultiple:0.95});
    s.addShape(pres.shapes.LINE,{x:M,y:y0+grh,w:CW,h:0,line:{color:LGRAY,width:0.75}});
    y0+=grh;
  });
  s.addText("Segnalazioni in carico al monitoraggio Service Control Room (S7). Le voci confluiscono anche nelle Note del workstream nel dettaglio.",
    {x:M,y:y0+0.16,w:CW,h:0.3,margin:0,fontFace:F,fontSize:9,italic:true,color:MGRAY,valign:"middle"});
  footer(s,page);
}

// ===== 138972 : cruscotto (3, senza Gantt) + dettaglio (4)
cruscotto("138972","Gestione unificata preadvising clienti — cruscotto", false, [],  // seg=null: segnalazioni rimosse (chiuse)
  [{d:"10/09",day:72,rag:GREEN,desc:"Rilascio unico S4+S6+144213 in produzione"},{d:"24/10",day:116,rag:GREEN,desc:"Switch palmari \u00b7 S9 Mongo + Add ON in prod"},{d:"da definire",rag:AMBER,desc:"Switch totale \u00b7 attivazione CR IPER"}],
  [{rag:AMBER,voce:"S4 · Switch totale sew_spedizioni_out_tot e palmari",owner:"Mereu / GA",impatto:"Chiusura definitiva S4 in produzione"},
   {rag:AMBER,voce:"S5 · InvioFile: test conclusi — preparazione documentazione e Test List per chiusura formale",owner:"Mereu / Allegrini",impatto:"Chiusura collaudo S5 e rilascio in produzione"},
   {rag:AMBER,voce:"S6 · File Impianti: verifiche in corso (ricicli CHG0194675)",owner:"Mereu / Irina Fine",impatto:"Chiusura collaudo S6"},
   {rag:AMBER,voce:"CR IPER: software rilasciato — attivazione da schedulare",owner:"Mereu",impatto:"Attivazione CR IPER in produzione"},
   {n:6,rag:AMBER,voce:"CR InvioEasy: test conclusi \u2014 documentazione di fine collaudi integrati in corso",owner:"Della Puppa",impatto:"Chiusura collaudo e rilascio in produzione CR InvioEasy"}],
  4, 0.3,
  {rows:[
     {name:"Add ON — Allarmi n. minimo file · Cron verifica stati monitoraggio",hld:"na",spec:"na",test:"done"},
     {name:"InvioEasy — configurazione mancante",hld:"done",spec:"todo",test:"done"},
     {name:"Recupero da PACCHI.ILP.INBOUND.ANAGLDV — preavviso da sistema IPER",hld:"done",spec:"todo",test:"prog"}
  ]},
  null);

focusDetail("138972","Dettaglio workstream","Vergeat · Gentile · Diego Mereu","progressivo (rif. singoli stream)",chipsFull,
  [
   {name:"S1 · Pubbl. sul new dati da Ermes (Invio File)",owner:"Mereu",rag:"green",stato:"Produzione",svil:{t:"concluso",done:true},coll:{t:"OK",done:true},prod:"03/07 · CHG0183133"},
   {name:"S2 · Switch PDB e PDW (sew_spedizioni_poste)",owner:"Mereu",rag:"green",stato:"Produzione",svil:{t:"concluso",done:true},coll:{t:"concluso",done:true},prod:{t:"08/07",done:true}},
   {name:"S3 · Dismiss. PRE_POSTE_NORM. (ce-dichiarato)",owner:"Mereu",rag:"green",stato:"Produzione",svil:{t:"concluso",done:true},coll:"\u2014",prod:"\u2014",note:"Dismissione componenti da schedulare"},
   {name:"S4 · ANA_LDV — Business Simulation palmari",owner:"Mereu",rag:"amber",stato:"In chiusura",svil:{t:"concluso",done:true},coll:{t:"concluso",done:true},prod:{t:"switch palmari 24/10",done:true},note:"PDB\u00b7PDW\u00b7OLP\u00b7TUP \u00b7 NA1 switch totale"},
   {name:"S5 · Generazione LDV — InvioFile",owner:"Mereu",rag:"green",stato:"Doc. chiusura",svil:{t:"concluso",done:true},coll:{t:"test conclusi",done:true},prod:"\u2014",note:"Doc. e Test List in preparazione"},
   {name:"S6 · Generazione file Impianti",owner:"Irina Fine",rag:"amber",stato:"Verifiche in corso",svil:{t:"concluso",done:true},coll:"riciclo in verifica",prod:"CHG0194675",note:"Verifiche in corso (NA3)"},
   {name:"S7 · Monitoraggio Service Control Room",owner:"Mereu",rag:"green",stato:"Chiuso",svil:{t:"concluso",done:true},coll:"\u2014",prod:{t:"chiuso 20/07",done:true}},
   {name:"S8 · Update dato normalizzato (WS · mySDA · old)",owner:"Mereu",rag:"green",stato:"Produzione",svil:{t:"concluso",done:true},coll:{t:"concluso",done:true},prod:{t:"rilasciato 22/09",done:true}},
   {name:"S9 · Ottimizz. verifica duplicato collection Mongo",owner:"Mereu",rag:"green",stato:"Chiuso",svil:{t:"concluso",done:true},coll:{t:"concluso",done:true},prod:{t:"attivato 04/11",done:true},note:"Rilasciato con 144208 · attivato e chiuso"},
   {name:"Add ON — Allarmi n. minimo file · Cron verifica stati",owner:"Mereu",rag:"green",stato:"Produzione",svil:{t:"concluso",done:true},coll:{t:"testato · TL condivisa",done:true},prod:{t:"rilasciato 24/10",done:true},note:"Rilasciato con la Fase 2 (144208)"},
   {name:"InvioEasy — configurazione mancante",owner:"Della Puppa",rag:"amber",stato:"Doc. fine collaudi integrati in corso",svil:{t:"concluso",done:true},coll:{t:"test conclusi",done:true},prod:"\u2014",note:"Documentazione in corso (NA6)"},
   {name:"CR IPER — preavviso da sistema IPER",owner:"Mereu",rag:"amber",stato:"Attesa attivazione",svil:{t:"concluso",done:true},coll:{t:"test conclusi",done:true},prod:"in prod. · da attivare",note:"Attivazione da schedulare (NA4)"},
   {name:"Stradario — riattivazione SENGI",owner:"Mereu",rag:"green",stato:"Produzione",svil:{t:"concluso",done:true},coll:"\u2014",prod:{t:"rilasciato 27/10",done:true},note:"SENGI riattivato"}
],5,{rH:0.255});

// ===== 144208 : cruscotto (6) + dettaglio (7) — 2ª posizione
cruscotto("144208","Preadvising Fase 2 \u2014 acquisizione file PDB \u2014 cruscotto", true,
  [
   {lab:"Acquisizione PDB + Dichiarato-builder",seg:[[0,18,AMBER],[23,24.5,GREEN],[26,69,GRAY,true]]},
   {lab:"Validatore BEP",seg:[[0,18,AMBER],[23,24.5,GREEN],[26,69,GRAY,true]]},
   {lab:"Integrazione BEP",seg:[[0,18,AMBER],[23,24.5,GREEN],[26,69,GRAY,true]]},
   {lab:"Integrazione SAP EM",seg:[[0,18,AMBER],[23,24.5,GREEN],[26,69,GRAY,true]]},
   {lab:"File di esiti",seg:[[0,18,AMBER],[23,24.5,GREEN],[26,69,GRAY,true]]},
   {lab:"Sviluppo Axway (Poste)",seg:[[0,18,AMBER],[23,24.5,GREEN],[26,69,GRAY,true]]}
  ],
  [{d:"19/10",day:18,rag:GREEN,desc:"UAT completato \u00b7 collaudo concluso"},{d:"24/10",day:23,rag:GREEN,desc:"Codice rilasciato in produzione"},{d:"da definire",rag:AMBER,desc:"Switch clienti \u2014 in attesa decisione Poste su attivazione di un cliente"}],
  [{n:1,rag:RED,voce:"Poste: decidere se attivare un cliente (avvio switch)",owner:"Poste",impatto:"Blocca l'avvio dello switch clienti (codice gi\u00e0 in produzione dal 24/10)"},
   {n:4,rag:BLUE,voce:"Caricamento e validazione DDT \u2014 da lavorare sotto altra iniziativa",owner:"ACN",impatto:"Funzionalit\u00e0 residua post UAT"},
   {n:5,rag:BLUE,voce:"Propagazione errori multipli su file feedback, configurabile per cliente",owner:"ACN",impatto:"Funzionalit\u00e0 residua post UAT"},
   {n:7,rag:BLUE,voce:"Riportare campo relativo a errore verificato su sistema esterno",owner:"ACN",impatto:"Funzionalit\u00e0 residua post UAT"}],
  6,0.20, null, null,
  [{rag:AMBER,voce:"Sistema BEP",owner:"Fenaroli / BEP",crit:"Alta",stato:"Implementato tramite reverse engineering codice mediation"}],
  {span:92,grid:[["Ott",0],["Nov",31],["Dic",61],["Gen",92]]}, 0.22);

focusDetail("144208","Dettaglio workstream","Vergeat \u00b7 Gentile \u00b7 Paolo Fenaroli","X10 (codice in produzione 24/10 \u00b7 switch in attesa di Poste)",chips208,
  [
   {name:"Acquisizione file PDB",owner:"Fenaroli",rag:"amber",stato:"Attesa switch",svil:{t:"concluso",done:true},coll:{t:"UAT 19/10",done:true},prod:{t:"in prod. 24/10",done:true},note:"Switch in attesa di Poste (NA1)"},
   {name:"Dichiarato-builder \u2014 implementazione mappe PDB",owner:"Fenaroli",rag:"amber",stato:"Attesa switch",svil:{t:"concluso",done:true},coll:{t:"UAT 19/10",done:true},prod:{t:"in prod. 24/10",done:true},note:"UAT concluso"},
   {name:"ce-dichiarato-validatore \u2014 implementazione validatore BEP",owner:"Fenaroli",rag:"amber",stato:"Attesa switch",svil:{t:"concluso",done:true},coll:{t:"UAT 19/10",done:true},prod:{t:"in prod. 24/10",done:true},note:"UAT concluso"},
   {name:"Integrazione con BEP",owner:"Fenaroli",rag:"amber",stato:"Attesa switch",svil:{t:"concluso",done:true},coll:{t:"UAT 19/10",done:true},prod:{t:"in prod. 24/10",done:true},note:"DIP1 (Sistema BEP) operativo \u00b7 UAT concluso"},
   {name:"Integrazione con SAP EM",owner:"Fenaroli",rag:"amber",stato:"Attesa switch",svil:{t:"concluso",done:true},coll:{t:"UAT 19/10",done:true},prod:{t:"in prod. 24/10",done:true},note:"UAT concluso"},
   {name:"Gestione e creazione file di esiti",owner:"Fenaroli",rag:"amber",stato:"Attesa switch",svil:{t:"concluso",done:true},coll:{t:"UAT 19/10",done:true},prod:{t:"in prod. 24/10",done:true},note:"UAT concluso"},
   {name:"Retrocompatibilit\u00e0 verso nodo",owner:"Fenaroli",rag:"amber",stato:"Attesa switch",svil:{t:"concluso",done:true},coll:{t:"UAT 19/10",done:true},prod:{t:"in prod. 24/10",done:true},note:"Sviluppo 100% \u00b7 UAT concluso"},
   {name:"Arricchimento da topic BEP",owner:"Fenaroli",rag:"amber",stato:"Attesa switch",svil:{t:"concluso",done:true},coll:{t:"UAT 19/10",done:true},prod:{t:"in prod. 24/10",done:true},note:"Sviluppo 100% \u00b7 UAT concluso"},
   {name:"Sviluppo Axway",owner:"Poste",rag:"amber",stato:"Attesa switch",svil:{t:"concluso",done:true},coll:{t:"UAT 19/10",done:true},prod:{t:"in prod. 24/10",done:true},note:"In carico a Poste \u00b7 UAT concluso \u00b7 NA1"}
  ],7,{rH:0.36});

// ===== 138975 : cruscotto (5) + dettaglio (6)
cruscotto("138975","Comunicazione esiti preadvising al cliente + portali — cruscotto · RISCHEDULATA", true,
  [
   {lab:"Consumer collection",seg:[[0,12,BLUE]]},
   {lab:"Collection BE (ttREPO)",seg:[[75,105,BLUE]]},
   {lab:"myPDB (team PDB)",seg:[[75,105,BLUE]]},
   {lab:"mySDA",seg:[[70,105,GRAY,true]]},
   {lab:"File esiti",seg:[[0,22,BLUE],[22,54,AMBER],[54,56,GREEN]]}
  ],
  [{d:"gen 27",day:122,rag:AMBER,desc:"Go live rischedulato — gennaio 2027"}],
  [{rag:AMBER,voce:"Collection BE (ttREPO / Innamorati): ICD ricevuti — sviluppo in corso",owner:"team ttREPO (Innamorati) / Tagliente",impatto:"Abilita myPDB, mySDA e test integrati 144216 · go live gennaio 2027"}],
  8,0.30, null, null, null,
  {span:153,grid:[["Set",0],["Ott",30],["Nov",61],["Dic",91],["Gen",122]]}, 0.40);

focusDetail("138975","Dettaglio workstream · RISCHEDULATA","Vergeat · Tagliente · Della Puppa","gennaio 2027 (rischedulato — era X10)",chipsHLD,
  [
   {name:"Consumer per popolamento collection",owner:"Mereu",rag:"green",stato:"Sviluppo",svil:{t:"completato (con ricicli)",done:true},coll:"\u2014",prod:"\u2014",note:"Punti aperti residui in gestione"},
   {name:"Collection BE",owner:"team ttREPO (Innamorati)",rag:"amber",stato:"Sviluppo",svil:"ICD ricevuti · sviluppo in corso",coll:"\u2014",prod:"\u2014",note:"NA1 · abilita myPDB/mySDA/144216"},
   {name:"myPDB",owner:"team PDB",rag:"amber",stato:"Sviluppo",svil:"in corso (dipende da Collection BE)",coll:"\u2014",prod:"\u2014"},
   {name:"mySDA",owner:"Della Puppa",rag:"amber",stato:"Condivisione pianificazione fine sviluppi",svil:"pianificazione fine sviluppi in condivisione",coll:"\u2014",prod:"\u2014"},
   {name:"File esiti",owner:"Della Puppa",rag:"green",stato:"Produzione",svil:{t:"concluso",done:true},coll:{t:"concluso",done:true},prod:{t:"25/10",done:true},note:"In produzione dal 25/10"}
  ],9,{rH:0.5});

// ===== 144213 e 146055 : CHIUSE — rimosse dal corpo del deck, riepilogate in ultima pagina

// ===== 144216 : cruscotto (10) + dettaglio (11)
cruscotto("144216","Customer Journey preavviso (NFEA/PIX) — cruscotto · RISCHEDULATA", true,
  [{lab:"Mock-up (approvato)",seg:[[0,57,BLUE]]},
   {lab:"Sviluppo integrazione (su ICD)",seg:[[62,78,BLUE]]},
   {lab:"Test integrati (conclusi) · attesa collaudo",seg:[[78,105,BLUE],[105,122,GRAY,true]]}],
  [{d:"gen 27",day:122,rag:AMBER,desc:"Go live rischedulato — gennaio 2027 (allineato a 138975)"}],
  [{rag:AMBER,voce:"In attesa di collaudo (test integrati conclusi)",owner:"Pellegrino / ttREPO",impatto:"Avvio collaudo · go live gennaio 2027"}],
  10,0.40, null, null,
  [{rag:AMBER,voce:"Dipendenza da 138975 (Collection BE ttREPO)",owner:"Tagliente / ttREPO",crit:"Alta",stato:"Collection disponibili in sviluppo — test integrati conclusi, in attesa di collaudo (16/12)"}],
  {span:153,grid:[["Set",0],["Ott",30],["Nov",61],["Dic",91],["Gen",122]]}, 0.40);

focusDetail("144216","Dettaglio workstream · RISCHEDULATA","Pellegrino (ref. fornitore)","gennaio 2027 (rischedulato — era X10)", chips216,
  [
   {name:"Mock-up",owner:"Pellegrino",rag:"green",stato:"Approvato",svil:{t:"approvato",done:true},coll:"N/A",prod:"N/A",note:"Condiviso 03/09 · approvato"},
   {name:"Sviluppo integrazione",owner:"Pellegrino",rag:"green",stato:"Conclusi",svil:{t:"conclusi su ICD · rilasciati in sviluppo con mock-up",done:true},coll:"\u2014",prod:"\u2014"},
   {name:"Test integrati",owner:"Pellegrino / ttREPO",rag:"green",stato:"In attesa di collaudo",svil:{t:"test integrati conclusi in ambiente di sviluppo",done:true},coll:"in attesa",prod:"\u2014",note:"Collection disponibili in sviluppo (DIP1)"}
  ],11,{rH:0.62});

// ===== 12-14 TODO 2027 (fonte: governance/sal/todo-2027.md; qui i testi sono sintetizzati)
// Vincoli: solo nel .md (colonna tolta dalla slide il 07/12 su richiesta di Diego).
function todoSlide(sub, sez, page){
  const s=pres.addSlide(); s.background={color:WHITE};
  header(s,"TODO 2027",sub);
  const cols=[["",0.35],["#",0.45],["Iniziativa",1.05],["Componente / attività",1.8],["Descrizione",CW-6.65],["Inizio",0.85],["Fine",0.85],["Stato",1.3]];
  const xs=[]; cols.reduce((x,c)=>{xs.push(x); return x+c[1];},M);
  let y=1.45; const tH=0.26, hH=0.28;
  sez.forEach(sc=>{
    s.addText(sc.t,{x:M,y:y,w:CW,h:tH,margin:0,fontFace:F,fontSize:10,bold:true,color:BLUE,charSpacing:0.5,valign:"middle"});
    y+=tH;
    s.addShape(pres.shapes.RECTANGLE,{x:M,y:y,w:CW,h:hH,fill:{color:NAVY},line:{type:"none"}});
    cols.forEach(([t,w],i)=>{ if(t) s.addText(t,{x:xs[i]+0.06,y:y,w:w-0.1,h:hH,margin:0,fontFace:F,fontSize:9,bold:true,color:WHITE,valign:"middle"}); });
    y+=hH;
    sc.rows.forEach((r,i)=>{ const rh=sc.rh[i], vin=r.vin||"da definire", ini0=r.da||"da definire", fin0=r.a||"da definire",
        desc=(r.note&&r.note!=="—")?r.cont+" · "+r.note:r.cont, muted=t=>t==="da definire";
      if(i%2===1) s.addShape(pres.shapes.RECTANGLE,{x:M,y:y,w:CW,h:rh,fill:{color:TINT},line:{type:"none"}});
      dot(s,xs[0]+0.1,y+rh/2-0.07,sc.col,0.14);
      [[r.n,{bold:true,color:NAVY}],[r.ini,{bold:true,color:NAVY}],[r.comp,{color:INK}],[desc,{color:INK}],
       [ini0,{color:muted(ini0)?MGRAY:INK,italic:muted(ini0)}],[fin0,{color:muted(fin0)?MGRAY:INK,italic:muted(fin0)}],
       [r.st,{bold:true,color:sc.col===GRAY?MGRAY:sc.col}]].forEach(([t,o],j)=>{
        s.addText(t,Object.assign({x:xs[j+1]+0.06,y:y,w:cols[j+1][1]-0.1,h:rh,margin:0,fontFace:F,fontSize:8,valign:"middle",lineSpacingMultiple:0.95},o)); });
      s.addShape(pres.shapes.LINE,{x:M,y:y+rh,w:CW,h:0,line:{color:LGRAY,width:0.75}});
      y+=rh;
    });
    y+=0.12;
  });
  s.addText("Testi sintetizzati: il dettaglio (descrizione, impatti, origine, date e vincoli) è in governance/sal/todo-2027.md.",
    {x:M,y:y+0.02,w:CW,h:0.28,margin:0,fontFace:F,fontSize:8.5,italic:true,color:MGRAY,valign:"middle"});
  footer(s,page);
}

todoSlide("Avvio 2027: switch clienti in produzione e rilasci",[
  {t:"S · SWITCH CLIENTI IN PRODUZIONE — AVVIO DELLE ATTIVITÀ 2027",col:PURPLE,rh:[0.42,0.34,0.42,0.34,0.34,0.34],rows:[
    {n:"S1",ini:"138972",comp:"Switch definitivo palmari",cont:"Switch definitivo dei palmari portando anche i canali SDA (switch totale sew_spedizioni_out_tot e palmari): switch il primo lunedì utile al rientro",note:"NA1 138972",da:"11/01",a:"11/01",st:"Da avviare"},
    {n:"S2",ini:"138972",comp:"Attivazione CR IPER (ILP) ❓",cont:"Attivazione del recupero da PACCHI.ILP.INBOUND.ANAGLDV (preavviso da sistema IPER): software già rilasciato",note:"NA4 138972",da:"11/01",a:"11/01",st:"Da avviare"},
    {n:"S3",ini:"138972",comp:"Switch clienti invio file SDA",cont:"Partire dalle postazioni dei clienti che inviavano i dati IF anche da login IS: con la generazione LDV abilitata ci passerebbero comunque",note:"—",da:"11/01",a:"14/02",st:"Da avviare"},
    {n:"S4",ini:"138972",comp:"Switch clienti InvioEasy SDA",cont:"Passaggio progressivo dei clienti SDA del canale InvioEasy al preadvising in produzione",note:"—",da:"25/01",a:"20/02",st:"Da avviare"},
    {n:"S5",ini:"144208",comp:"Switch clienti PDB",cont:"Passaggio progressivo dei clienti PDB (codice in produzione dal 24/10)",note:"In attesa decisione Poste (NA1 144208)",da:"25/01",a:"20/02",st:"Da avviare"},
    {n:"S6",ini:"138972",comp:"Switch file impianti",cont:"Switch definitivo della generazione e dell'invio dei file impianti (oggi produzione parallela old/new; verifiche ricicli CHG0194675)",note:"NA3 138972",da:"25/01",a:"01/02",st:"Da avviare"}]},
  {t:"A · SVILUPPI COMPLETATI IN COLLAUDO, DA RILASCIARE IN PRODUZIONE",col:AMBER,rh:[0.56,0.32],rows:[
    {n:"A1",ini:"138972",comp:"ce-dichiarato 26.11.04",cont:"File impianti: bugfix codici PEDI (DHL via REGEX) e LDV madre (DHL internazionale; multicollo). Normalizzatore: bugfix provincia_estesa_normalizzato (preadvising-enrichment)",note:"Manuale di installazione",st:"Da rilasciare"},
    {n:"A2",ini:"Cross-iniziativa",comp:"ce-stradario 26.11.05",cont:"Fix ed enhancement",note:"—",st:"Da rilasciare"}]}
],12);

todoSlide("Completamenti, sviluppi in corso e da autorizzare",[
  {t:"B · SVILUPPI GIÀ IN PRODUZIONE, DA COMPLETARE",col:AMBER,rh:[0.44],rows:[
    {n:"B1",ini:"144208",comp:"ce-stradario 26.11.03",cont:"Normalizzatore evoluto: nuova chiamata al servizio GeoPlus, normalizzazione per cliente",note:"Autenticazione GeoPlus non terminata; accesso al topic tt2.precedimi",st:"In prod., da completare"}]},
  {t:"C · SVILUPPI IN CORSO",col:BLUE,rh:[1.42],rows:[
    {n:"C1",ini:"da assegnare",comp:"Preadvising · sorgenti non standard SDA",cont:"Rilascio in collaudo new fatto; rilascio in collaudo old in corso, entro il 18/12. Rilascio new in produzione il 24/01.\nPubblicazione da canali non standard:\nA \u00b7 e-commerce ARES web - clicon_selez_dati_sew_pre_fil_sub_a_pp\nB \u00b7 UPS con destinazione Italia - clicon_selez_dati_sew_pre_fil_sub_b_pp\nC \u00b7 ritorno amministrativo - clicon_selez_dati_sew_pre_fil_sub_c_pp\nM \u00b7 porto assegnato stampate da ERMES - clicon_selez_dati_sew_pre_fil_sub_m_pp\nN \u00b7 LDV cartacee in porto assegnato ritirate - clicon_selez_dati_sew_pre_fil_sub_n_pp\nP \u00b7 canale bancario - clicon_selez_dati_sew_pre_fil_sub_p_pp \u2753 (gi\u00e0 da sew_spedizioni_work canale BNC?)",note:"\u2014",vin:"da definire",a:"24/01",st:"Collaudo old entro 18/12"}]},
  {t:"D · SVILUPPI DA AUTORIZZARE",col:BLUE,rh:[0.36,0.36],rows:[
    {n:"D1",ini:"144208",comp:"Nuovo microservizio",cont:"Migrazione della creazione del file impianti da ce-dichiarato a un nuovo microservizio",note:"—",st:"Da autorizzare"},
    {n:"D2",ini:"144208",comp:"ce-dichiarato",cont:"Nuova gestione della normalizzazione degli indirizzi con CAP fittizio",note:"—",st:"Da autorizzare"}]}
],13);

todoSlide("Nuove attività",[
  {t:"E · NUOVE ATTIVITÀ",col:GRAY,rh:[0.56,0.56,0.36,0.36,0.44,0.36,0.36],rows:[
    {n:"E1",ini:"da assegnare",comp:"ce-dichiarato-adapter · consumer-sew_sped_poste",cont:"Rimozione di id_postazione e codice_postazione dal tracciato unico per i PDB (preadvising.completed); SEW_SPEDIZIONI_POSTE / Extender invariati, valori da id_cliente",note:"Interna · origine Allegrini, segnalazioni impianti (Nardiello)",st:"Da pianificare"},
    {n:"E2",ini:"da assegnare",comp:"Acquisizione variazioni",cont:"Variazioni del preavviso: ripercorrono il processo, nuova normalizzazione dell'indirizzo, tracciate in console (aperti: tenuta normalizzazione, ruolo arricchimento, cosa si può variare)",note:"Esterna · origine PCL",vin:"Convocare impianti/hub, filiali, palmari, ttREPO",st:"Da pianificare"},
    {n:"E3",ini:"da assegnare",comp:"Console · state-machine-handler · bff",cont:"Recupero e riprocesso del preavviso, fruibile anche dalla console di monitoraggio",note:"Interna (noi, GA, utente)",vin:"da definire",st:"Da pianificare"},
    {n:"E4",ini:"da assegnare",comp:"Ermes · console",cont:"Riscontro di acquisizione del dato da parte dei sistemi: oggi il monitoraggio si ferma alla messa a disposizione",note:"Esterna · origine PCL",vin:"Coinvolgere i sistemi da tracciare",st:"Da pianificare"},
    {n:"E5",ini:"da assegnare",comp:"ce-dichiarato-smistatore",cont:"Divisione in ce-dichiarato-smistatore (Ermes) e nuovo ce-dichiarato-palmari, oggi spesso rilasciato per una sola funzione",note:"Interna · origine Diego",vin:"Solo se ANA_LDV non viene dismessa a breve",st:"Da pianificare"},
    {n:"E6",ini:"da assegnare",comp:"event-handler-monitoring · state-machine",cont:"Data di caricamento del file nell'evento di chiusura file, per la verifica dei tempi da parte di PCL",note:"Interna · origine PCL",vin:"da definire",st:"Da pianificare"},
    {n:"E7",ini:"da assegnare",comp:"Normalizzazione indirizzo",cont:"Nuova configurazione (tabella) per un comportamento dedicato su indirizzi particolari, es. Amazon \"rue Pilates\"",note:"—",vin:"da definire",st:"Da pianificare"}]}
],14);

// ===== 15 INIZIATIVE CHIUSE
(function(){
  const s=pres.addSlide(); s.background={color:WHITE};
  header(s,"Iniziative chiuse","Riepilogo iniziative completate e rilasciate in produzione");

  const closed=[
    {id:"144213",nm:"Area Quadrature \u2014 Dashboard tecnica file preavviso",prj:"PRJ0049426",
     data:"10/09/2026",amb:"Cloud",ref:"Vergeat \u00b7 Gentile \u00b7 Colucci",
     dl:[["HLD","done"],["Spec. Funzionale","done"],["Doc. Progettuale","done"],["Test List","done"],["Scheda sicurezza","done"]],
     desc:"Console di monitoraggio rilasciata nell'ambito del rilascio unico con 138972 (S4+S6). Collaudo concluso, nessuna attivit\u00e0 prevista on prem."},
    {id:"146055",nm:"Validazione del CAP / Localit\u00e0",prj:"(PRJ da definire)",
     data:"10/09/2026",amb:"Cloud",ref:"Vergeat \u00b7 Gentile \u00b7 Mereu",
     dl:[["HLD","done"],["Spec. Funzionale","no"],["Doc. Progettuale","na"],["Test List","no"],["Scheda sicurezza","no"]],
     desc:"Collaudo utente del 31/08 superato, riciclo sviluppato e verificato. Dipendenza sulla lista CAP generici (PCL) superata dal rilascio."}
  ];

  const dmap={done:{bg:GREENBG,ln:GREEN,dt:GREEN,tx:"prodotto",tc:GREEN},
              no:{bg:"F2F2F3",ln:GRAY,dt:GRAY,tx:"non emesso",tc:MGRAY},
              na:{bg:"F2F2F3",ln:GRAY,dt:GRAY,tx:"Non applicabile",tc:MGRAY}};

  const cardH=2.42, gap=0.28;
  let cy=1.58;
  closed.forEach(r=>{
    s.addShape(pres.shapes.ROUNDED_RECTANGLE,{x:M,y:cy,w:CW,h:cardH,rectRadius:0.07,fill:{color:TINT},line:{color:LGRAY,width:1}});
    s.addShape(pres.shapes.RECTANGLE,{x:M,y:cy,w:0.08,h:cardH,fill:{color:GREEN},line:{type:"none"}});

    // testata: ID + nome + pill CHIUSA
    s.addText(r.id,{x:M+0.28,y:cy+0.10,w:1.35,h:0.36,margin:0,fontFace:F,fontSize:19,bold:true,color:NAVY,valign:"middle"});
    s.addText(r.nm,{x:M+1.70,y:cy+0.10,w:6.4,h:0.36,margin:0,fontFace:F,fontSize:12,bold:true,color:INK,valign:"middle"});
    s.addShape(pres.shapes.ROUNDED_RECTANGLE,{x:PW-M-1.35,y:cy+0.13,w:1.2,h:0.30,rectRadius:0.15,fill:{color:GREEN},line:{type:"none"}});
    s.addText("CHIUSA",{x:PW-M-1.35,y:cy+0.13,w:1.2,h:0.30,margin:0,fontFace:F,fontSize:9,bold:true,color:WHITE,align:"center",charSpacing:0.6,valign:"middle"});
    s.addText(r.prj,{x:M+0.28,y:cy+0.44,w:1.6,h:0.22,margin:0,fontFace:F,fontSize:8,color:MGRAY,valign:"middle"});

    // riga meta: data chiusura | ambiente | referenti
    const my=cy+0.70, mh=0.44, mw=(CW-0.5-2*0.16)/3;
    [["Data chiusura · rilascio in produzione",r.data,GREEN],["Ambiente",r.amb,NAVY],["Referenti",r.ref,NAVY]].forEach(([lab,val,col],i)=>{
      const mx=M+0.28+i*(mw+0.16);
      s.addShape(pres.shapes.ROUNDED_RECTANGLE,{x:mx,y:my,w:mw,h:mh,rectRadius:0.05,fill:{color:WHITE},line:{color:LGRAY,width:1}});
      s.addText(lab.toUpperCase(),{x:mx+0.12,y:my+0.03,w:mw-0.2,h:0.17,margin:0,fontFace:F,fontSize:7,bold:true,color:MGRAY,charSpacing:0.5,valign:"middle"});
      s.addText(val,{x:mx+0.12,y:my+0.20,w:mw-0.2,h:0.21,margin:0,fontFace:F,fontSize:9.5,bold:true,color:col,valign:"middle"});
    });

    // deliverable
    const dy=cy+1.26;
    s.addText("DELIVERABLE",{x:M+0.28,y:dy,w:3,h:0.20,margin:0,fontFace:F,fontSize:8.5,bold:true,color:BLUE,charSpacing:0.5,valign:"middle"});
    const n=r.dl.length, dgap=0.14, dw=(CW-0.5-(n-1)*dgap)/n, dh=0.52;
    r.dl.forEach(([nm2,k],i)=>{
      const dx=M+0.28+i*(dw+dgap), c=dmap[k];
      s.addShape(pres.shapes.ROUNDED_RECTANGLE,{x:dx,y:dy+0.24,w:dw,h:dh,rectRadius:0.06,fill:{color:c.bg},line:{color:c.ln,width:1}});
      s.addText(nm2,{x:dx+0.12,y:dy+0.28,w:dw-0.2,h:0.22,margin:0,fontFace:F,fontSize:9,bold:true,color:NAVY,valign:"middle"});
      dot(s,dx+0.12,dy+0.53,c.dt,0.10);
      s.addText(c.tx,{x:dx+0.26,y:dy+0.49,w:dw-0.34,h:0.19,margin:0,fontFace:F,fontSize:7.5,bold:true,color:c.tc,valign:"middle"});
    });

    // esito
    s.addText([{text:"Esito  ",options:{bold:true,color:BLUE,fontSize:8.5}},{text:r.desc,options:{color:INK,fontSize:8.5}}],
      {x:M+0.28,y:cy+2.04,w:CW-0.5,h:0.30,margin:0,fontFace:F,valign:"middle",lineSpacingMultiple:0.95});

    cy+=cardH+gap;
  });

  s.addText("Le iniziative chiuse escono dal perimetro di monitoraggio attivo del SAL: nessuna azione aperta, nessuna dipendenza residua.",
    {x:M,y:cy+0.06,w:CW,h:0.28,margin:0,fontFace:F,fontSize:9,italic:true,color:MGRAY,valign:"middle"});
  footer(s,15);
})();

fs.mkdirSync(path.dirname(OUT), {recursive:true});
pres.writeFile({fileName:OUT}).then(f=>console.log("OK",f));