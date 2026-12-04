// Deck Scadenze ADI PCL-127 — traccia indipendente dal SAL (R1).
// Legge la tabella "Attività" di scadenze_log.md: i dati stanno solo nel log.
// Stile, palette, header e footer copiati dalle convenzioni del deck SAL (nessun require dei file SAL).
//
// Uso: node governance/scadenze/build_scadenze.js [file.pptx]
//   output: 1) argomento, 2) variabile SCAD_OUT, 3) governance/output/SCADENZE_PCL127_<YYYYMMDD>.pptx
//   data di riferimento: variabile SCAD_DATA (gg/mm/aaaa), altrimenti "Data di riferimento" del log.
const pptxgen = require("pptxgenjs");
const fs = require("fs"), path = require("path");

const LOG = path.join(__dirname, "scadenze_log.md");
const INIZIATIVE = [
  {id:"138972", nm:"Digital Evolution — Gestione unificata preadvising clienti"},
  {id:"144208", nm:"Preadvising Fase 2 — acquisizione file PDB"},
  {id:"146055", nm:"Validazione del CAP / Località — chiusa 10/09 (solo storico)"}
];
const COLONNE = ["ID","Iniziativa","Attività","Owner","Tipo","Data fine","Stato","Note"];

// ---------- lettura del log
function parseData(t){
  const m=/^(\d{2})\/(\d{2})\/(\d{4})$/.exec((t||"").trim());
  return m ? new Date(Date.UTC(+m[3], +m[2]-1, +m[1])) : null;
}
function leggiLog(file){
  const righe=fs.readFileSync(file,"utf8").split(/\r?\n/);
  const rif=(righe.find(r=>r.startsWith("**Data di riferimento:**"))||"").replace("**Data di riferimento:**","").trim();
  const i0=righe.findIndex(r=>r.trim()==="## Attività");
  if(i0<0) throw new Error("Sezione '## Attività' non trovata in "+file);
  const tab=[];
  for(let i=i0+1;i<righe.length;i++){
    const r=righe[i].trim();
    if(!r.startsWith("|")){ if(tab.length) break; else continue; }
    tab.push(r.replace(/^\||\|$/g,"").split("|").map(c=>c.trim()));
  }
  const head=tab.shift(); tab.shift(); // intestazione + separatore
  if(!head || head.join("|")!==COLONNE.join("|"))
    throw new Error("Colonne della tabella Attività inattese: "+(head||[]).join(" | "));
  const att=tab.map(c=>{ const o={}; COLONNE.forEach((k,j)=>o[k]=c[j]||""); o.data=parseData(o["Data fine"]); return o; });
  att.forEach(a=>{ if(!INIZIATIVE.some(x=>x.id===a.Iniziativa)) throw new Error("Iniziativa fuori perimetro Scadenze: "+a.Iniziativa+" ("+a.ID+")"); });
  return {rif, att};
}

const {rif, att} = leggiLog(LOG);
const RIF = parseData(process.env.SCAD_DATA || rif);
if(!RIF) throw new Error("Data di riferimento mancante o non valida (gg/mm/aaaa): "+(process.env.SCAD_DATA||rif));
const pad=n=>String(n).padStart(2,"0");
const RIF_GMA=pad(RIF.getUTCDate())+"/"+pad(RIF.getUTCMonth()+1)+"/"+RIF.getUTCFullYear();
const RIF_YMD=RIF.getUTCFullYear()+pad(RIF.getUTCMonth()+1)+pad(RIF.getUTCDate());
const OUT = path.resolve(process.argv[2] || process.env.SCAD_OUT ||
  path.join(__dirname, "..", "output", "SCADENZE_PCL127_" + RIF_YMD + ".pptx"));

// ---------- convenzioni SAL (copiate, vedi governance/docs/specifica-deck-sal.md)
const pres = new pptxgen();
pres.layout = "LAYOUT_WIDE";
pres.author = "RTI";
pres.title = "Scadenze ADI PCL-127";
const BLUE="0846B8", NAVY="002B7F", YELLOW="FFDD00", DGRAY="58595B", MGRAY="8A8C90",
      LGRAY="ECECEE", TINT="F5F7FB", WHITE="FFFFFF", INK="2B2B2E",
      GREEN="2E9E4F", AMBER="F5A623", RED="D0021B", GRAY="B4B6BA";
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
  slide.addText("ADI PCL-127  ·  Scadenze  ·  Confidenziale  ·  v1.0",
    {x:3.0,y:fy,w:7.3,h:PH-fy,margin:0,fontFace:F,fontSize:9.5,color:DGRAY,align:"center",valign:"middle"});
  slide.addShape(pres.shapes.RECTANGLE,{x:PW-0.95,y:fy,w:0.95,h:PH-fy,fill:{color:DGRAY},line:{type:"none"}});
  slide.addText(String(page),{x:PW-0.95,y:fy,w:0.95,h:PH-fy,margin:0,fontFace:F,fontSize:12,bold:true,color:WHITE,align:"center",valign:"middle"});
}
function dot(slide,x,y,color,d){d=d||0.16;slide.addShape(pres.shapes.OVAL,{x:x,y:y,w:d,h:d,fill:{color:color},line:{type:"none"}});}

// ---------- classificazione rispetto alla data di riferimento
const CLASSI={
  scaduta:{lab:"Scaduta",col:RED},
  sette:{lab:"Entro 7 giorni",col:AMBER},
  futura:{lab:"Futura",col:GREEN},
  dadef:{lab:"Da definire",col:GRAY},
  chiusa:{lab:"Chiusa",col:NAVY}
};
function classe(a){
  if(a.Stato==="Chiusa") return "chiusa";
  if(!a.data) return "dadef";
  const gg=Math.round((a.data-RIF)/86400000);
  return gg<0 ? "scaduta" : gg<=7 ? "sette" : "futura";
}
att.forEach(a=>a.cl=classe(a));
const perData=(a,b)=> (a.data?0:1)-(b.data?0:1) || (a.data&&b.data ? a.data-b.data : 0);
const aperte=att.filter(a=>a.cl!=="chiusa").sort(perData);

// ---------- tabella generica (stile tabelle SAL: testata navy, righe alternate TINT)
function tabella(s, y0, cols, rows, rh){
  const hh=0.36;
  s.addShape(pres.shapes.RECTANGLE,{x:M,y:y0,w:CW,h:hh,fill:{color:NAVY},line:{type:"none"}});
  let x=M;
  cols.forEach(c=>{ if(c.t) s.addText(c.t,{x:x+0.06,y:y0,w:c.w-0.1,h:hh,margin:0,fontFace:F,fontSize:9.5,bold:true,color:WHITE,valign:"middle",align:c.al||"left"}); x+=c.w; });
  let y=y0+hh;
  rows.forEach((r,i)=>{
    if(i%2===1) s.addShape(pres.shapes.RECTANGLE,{x:M,y:y,w:CW,h:rh,fill:{color:TINT},line:{type:"none"}});
    let cx=M;
    cols.forEach(c=>{
      const v=c.v(r);
      if(c.dot) dot(s,cx+(c.w-0.15)/2,y+rh/2-0.075,v,0.15);
      else s.addText(v.text!==undefined?v.text:v,{x:cx+0.06,y:y,w:c.w-0.1,h:rh,margin:0,fontFace:F,fontSize:8.5,
        bold:!!(v.bold||c.bold),color:v.color||c.color||INK,valign:"middle",align:c.al||"left",lineSpacingMultiple:0.95});
      cx+=c.w;
    });
    s.addShape(pres.shapes.LINE,{x:M,y:y+rh,w:CW,h:0,line:{color:LGRAY,width:0.75}});
    y+=rh;
  });
  return y;
}
const blocchi=(arr,n)=>{ const out=[]; for(let i=0;i<arr.length;i+=n) out.push(arr.slice(i,i+n)); return out.length?out:[[]]; };
const testoStato=a=> a.Stato==="Bloccata" ? {text:"Bloccata",color:RED,bold:true}
  : a.Stato==="Chiusa" ? {text:"Chiusa",color:GREEN,bold:true} : {text:a.Stato,color:INK};
const testoData=a=> a.data ? {text:a["Data fine"]+(a.Tipo==="E"?" (E)":" (P)"),color:a.cl==="scaduta"?RED:INK,bold:a.cl==="scaduta"||a.cl==="sette"}
  : {text:"da definire",color:MGRAY};
function legenda(s, y){
  let lx=M;
  ["scaduta","sette","futura","dadef"].forEach(k=>{ dot(s,lx,y+0.07,CLASSI[k].col,0.13);
    s.addText(CLASSI[k].lab,{x:lx+0.2,y:y,w:1.5,h:0.28,margin:0,fontFace:F,fontSize:9,color:DGRAY,valign:"middle"}); lx+=1.65; });
  s.addText("Classificazione rispetto alla data di riferimento "+RIF_GMA+". (P) data pianificata · (E) data effettiva.",
    {x:lx+0.1,y:y,w:PW-M-lx-0.1,h:0.28,margin:0,fontFace:F,fontSize:8.5,italic:true,color:MGRAY,valign:"middle"});
}

let page=1;
// ===== COVER
(function(){
  const s=pres.addSlide(); s.background={color:WHITE};
  s.addShape(pres.shapes.RECTANGLE,{x:0,y:0,w:0.55,h:0.42,fill:{color:"7BA0D6"},line:{type:"none"}});
  s.addText("Scadenze — ADI PCL-127",{x:M,y:2.55,w:10.5,h:0.9,margin:0,fontFace:F,fontSize:40,bold:true,italic:true,color:BLUE,valign:"middle"});
  s.addShape(pres.shapes.RECTANGLE,{x:M,y:3.55,w:CW,h:0.06,fill:{color:YELLOW},line:{type:"none"}});
  s.addShape(pres.shapes.RECTANGLE,{x:PW-0.9,y:3.53,w:0.35,h:0.10,fill:{color:DGRAY},line:{type:"none"}});
  s.addText("RTI",{x:M,y:3.85,w:8,h:0.4,margin:0,fontFace:F,fontSize:15,bold:true,color:NAVY,charSpacing:1,valign:"middle"});
  s.addText("Attività aperte e date di fine · 138972 · 144208 · 146055",{x:M,y:4.25,w:9,h:0.35,margin:0,fontFace:F,fontSize:12,color:MGRAY,valign:"middle"});
  s.addText([{text:"Aggiornamento al "+RIF_GMA,options:{bold:true,fontSize:16,color:DGRAY}}],
    {x:PW-M-5.2,y:5.7,w:5.2,h:0.8,margin:0,fontFace:F,align:"right",valign:"middle"});
  s.addShape(pres.shapes.RECTANGLE,{x:0,y:6.95,w:PW,h:0.55,fill:{color:YELLOW},line:{type:"none"}});
  s.addText([{text:"Poste",options:{bold:true,color:NAVY}},{text:"italiane",options:{color:NAVY}}],
    {x:M,y:6.95,w:3,h:0.55,margin:0,fontFace:F,fontSize:16,valign:"middle"});
  page++;
})();

// ===== RIEPILOGO (attività aperte in ordine di data)
(function(){
  const conta=k=>aperte.filter(a=>a.cl===k).length;
  const colsR=[
    {t:"",w:0.4,dot:true,v:a=>CLASSI[a.cl].col},
    {t:"Data fine",w:1.45,v:testoData},
    {t:"Iniziativa",w:1.0,bold:true,color:NAVY,v:a=>a.Iniziativa},
    {t:"Attività",w:5.6,v:a=>a["Attività"]},
    {t:"Owner",w:1.9,v:a=>a.Owner},
    {t:"Stato",w:CW-0.4-1.45-1.0-5.6-1.9,v:testoStato}
  ];
  const pag=blocchi(aperte,12);
  pag.forEach((rows,pi)=>{
    const s=pres.addSlide(); s.background={color:WHITE};
    header(s,"Riepilogo scadenze","Attività aperte in ordine di data di fine"+(pag.length>1?" ("+(pi+1)+"/"+pag.length+")":""));
    // tessere conteggio
    const tw=(CW-3*0.2)/4;
    ["scaduta","sette","futura","dadef"].forEach((k,i)=>{
      const x=M+i*(tw+0.2);
      s.addShape(pres.shapes.ROUNDED_RECTANGLE,{x:x,y:1.5,w:tw,h:0.62,rectRadius:0.06,fill:{color:TINT},line:{color:LGRAY,width:1}});
      s.addShape(pres.shapes.RECTANGLE,{x:x,y:1.5,w:0.08,h:0.62,fill:{color:CLASSI[k].col},line:{type:"none"}});
      s.addText(String(conta(k)),{x:x+0.25,y:1.5,w:0.8,h:0.62,margin:0,fontFace:F,fontSize:22,bold:true,color:NAVY,valign:"middle"});
      s.addText(CLASSI[k].lab.toUpperCase(),{x:x+1.05,y:1.5,w:tw-1.15,h:0.62,margin:0,fontFace:F,fontSize:9.5,bold:true,color:MGRAY,charSpacing:0.5,valign:"middle"});
    });
    const yEnd = rows.length ? tabella(s,2.32,colsR,rows,0.33)
      : (s.addText("Nessuna attività aperta.",{x:M,y:2.4,w:CW,h:0.4,margin:0,fontFace:F,fontSize:11,color:MGRAY}), 2.8);
    legenda(s, Math.min(yEnd+0.12, 6.66));
    footer(s,page++);
  });
})();

// ===== UNA SLIDE PER INIZIATIVA (aperte per data, poi chiuse dalla piu recente)
INIZIATIVE.forEach(ini=>{
  const sue=att.filter(a=>a.Iniziativa===ini.id);
  const ap=sue.filter(a=>a.cl!=="chiusa").sort(perData);
  const ch=sue.filter(a=>a.cl==="chiusa").sort((a,b)=>(b.data||0)-(a.data||0));
  const colsI=[
    {t:"",w:0.4,dot:true,v:a=>CLASSI[a.cl].col},
    {t:"ID",w:0.75,color:MGRAY,v:a=>a.ID},
    {t:"Attività",w:4.75,v:a=>a["Attività"]},
    {t:"Owner",w:1.65,v:a=>a.Owner},
    {t:"Data fine",w:1.45,v:testoData},
    {t:"Stato",w:0.95,v:testoStato},
    {t:"Note",w:CW-0.4-0.75-4.75-1.65-1.45-0.95,color:DGRAY,v:a=>a.Note==="—"?"":a.Note}
  ];
  const pag=blocchi(ap.concat(ch),12);
  pag.forEach((rows,pi)=>{
    const s=pres.addSlide(); s.background={color:WHITE};
    header(s,"Scadenze "+ini.id, ini.nm+(pag.length>1?" ("+(pi+1)+"/"+pag.length+")":""));
    s.addText(ap.length+" aperte · "+ch.length+" chiuse (storico)",{x:M,y:1.45,w:CW,h:0.3,margin:0,fontFace:F,fontSize:11,bold:true,color:BLUE,charSpacing:0.5,valign:"middle"});
    const yEnd=tabella(s,1.85,colsI,rows,0.36);
    legenda(s, Math.min(yEnd+0.12, 6.66));
    footer(s,page++);
  });
});

fs.mkdirSync(path.dirname(OUT), {recursive:true});
pres.writeFile({fileName:OUT}).then(f=>console.log("OK",f,"("+(page-1)+" slide, riferimento "+RIF_GMA+")"));
