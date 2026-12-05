/* Controversy: the tab bar shared by every game.
   To add a new game, add one line to GAMES below and give the page <script src="controversy.js"></script>. */
(function(){
  const GAMES=[
    {code:"AOD",name:"Argument of the Day",desc:"Pick a side. See who agrees.",href:"./",dot:"conic-gradient(#FF3B1F 0 50%,#2F5BFF 0 100%)",glow:"rgba(176,60,255,.55)"},
    {code:"ROR",name:"Read the Room",desc:"Slide your answer. See where everyone landed.",href:"ror.html",dot:"#FFD60A",glow:"rgba(255,214,10,.55)"},
    {code:"???",name:"Next game",desc:"Dropping soon. Stay tuned.",soon:true,dot:"repeating-linear-gradient(45deg,#666 0 3px,#333 3px 6px)",glow:"rgba(255,255,255,.2)"}
  ];
  const page=(location.pathname.split("/").pop()||"index.html").toLowerCase();
  const isActive=g=>g.href==="./"?(page===""||page==="index.html"):page===g.href;

  if(!document.querySelector('link[data-cv-font]')){
    const l=document.createElement("link");l.rel="stylesheet";l.dataset.cvFont="1";
    l.href="https://fonts.googleapis.com/css2?family=Pixelify+Sans:wght@500;700&display=swap";document.head.appendChild(l);
  }
  const css=`
  .cv{position:relative;z-index:5;display:flex;justify-content:center;padding:12px max(4vw,12px) 0}
  .cv-bar{display:flex;align-items:center;gap:6px;padding:6px;border-radius:18px;max-width:100%;
    background:linear-gradient(135deg,rgba(255,255,255,.11),rgba(255,255,255,.05));border:1px solid rgba(255,255,255,.16);
    -webkit-backdrop-filter:blur(16px) saturate(140%);backdrop-filter:blur(16px) saturate(140%);box-shadow:0 10px 40px rgba(0,0,0,.35),inset 0 1px 0 rgba(255,255,255,.12)}
  .cv-logo{font:700 14px/1 "Pixelify Sans",monospace;letter-spacing:.14em;color:#fff;padding:0 10px 0 8px;white-space:nowrap;text-decoration:none;opacity:.9}
  .cv-logo span{color:#FFD60A}
  .cv-tab{position:relative;display:flex;align-items:center;gap:8px;height:38px;padding:0 12px;border-radius:12px;color:#F5F5FA;text-decoration:none;
    border:1px solid transparent;transition:transform .25s cubic-bezier(.2,.8,.2,1),background .25s,border-color .25s,box-shadow .25s;white-space:nowrap}
  .cv-tab i{flex:none;width:12px;height:12px;border-radius:3px;background:var(--dot)}
  .cv-code{font:700 15px/1 "Pixelify Sans",monospace;letter-spacing:.08em}
  .cv-more{display:flex;flex-direction:column;justify-content:center;max-width:0;overflow:hidden;opacity:0;
    transition:max-width .35s cubic-bezier(.2,.8,.2,1),opacity .25s;line-height:1.1}
  .cv-more strong{font:700 13px "DM Sans",system-ui,sans-serif}
  .cv-more small{font:500 11px "DM Sans",system-ui,sans-serif;color:#B9B9C9}
  .cv-tab:hover,.cv-tab:focus-visible{transform:scale(1.08);background:rgba(255,255,255,.1);border-color:rgba(255,255,255,.2);box-shadow:0 0 26px var(--glow);z-index:2}
  .cv-tab:hover .cv-more,.cv-tab:focus-visible .cv-more{max-width:280px;opacity:1}
  .cv-tab[aria-current]{background:rgba(255,255,255,.14);border-color:rgba(255,255,255,.28);box-shadow:0 0 18px var(--glow)}
  .cv-tab.soon{opacity:.55;cursor:default}
  .cv-tab:focus-visible{outline:2px solid #fff;outline-offset:2px}
  @media (hover:none){
    .cv-tab:hover{transform:none;box-shadow:none;background:transparent;border-color:transparent}
    .cv-tab:hover .cv-more{max-width:0;opacity:0}
    .cv-tab[aria-current],.cv-tab[aria-current]:hover{background:rgba(255,255,255,.14);border-color:rgba(255,255,255,.28);box-shadow:0 0 18px var(--glow)}
  }
  @media (max-width:420px){.cv-logo{font-size:12px;letter-spacing:.1em;padding:0 6px}.cv-tab{padding:0 10px}}
  @media (prefers-reduced-motion:reduce){.cv-tab,.cv-more{transition:none}}`;
  const st=document.createElement("style");st.textContent=css;document.head.appendChild(st);

  const nav=document.createElement("nav");nav.className="cv";nav.setAttribute("aria-label","Controversy games");
  nav.innerHTML=`<div class="cv-bar"><a class="cv-logo" href="./">CONTRO<span>V</span>ERSY</a>${GAMES.map(g=>{
    const inner=`<i></i><b class="cv-code">${g.code}</b><span class="cv-more"><strong>${g.name}</strong><small>${g.desc}</small></span>`;
    const style=`--dot:${g.dot};--glow:${g.glow}`;
    return g.soon?`<span class="cv-tab soon" style="${style}" tabindex="0" title="${g.name}">${inner}</span>`
      :`<a class="cv-tab" style="${style}" href="${g.href}"${isActive(g)?' aria-current="page"':""}>${inner}</a>`}).join("")}</div>`;
  const mount=()=>document.body.insertBefore(nav,document.body.firstChild);
  if(document.body)mount();else document.addEventListener("DOMContentLoaded",mount);
})();
