/* Controversy: the tab bar and live player counter shared by every page.
   To add a new game, add one line to GAMES below and give the page <script src="controversy.js"></script>. */
(function(){
  const GAMES=[
    {code:"AOD",name:"Argument of the Day",desc:"Pick a side. See who agrees.",href:"aod.html",dot:"conic-gradient(#FF3B1F 0 50%,#2F5BFF 0 100%)",glow:"rgba(176,60,255,.55)"},
    {code:"ROR",name:"Read the Room",desc:"Slide your answer. See where everyone landed.",href:"ror.html",dot:"#FFD60A",glow:"rgba(255,214,10,.55)"},
    {code:"OTM",name:"Off the Map",desc:"5 facts. 1 mystery country. 3 minutes.",href:"otm.html",dot:"radial-gradient(circle at 35% 30%,#7FD8FF,#2E8BFF 55%,#0A2A5C)",glow:"rgba(46,139,255,.6)"},
    {code:"???",name:"Next game",desc:"Dropping soon. Stay tuned.",soon:true,dot:"repeating-linear-gradient(45deg,#666 0 3px,#333 3px 6px)",glow:"rgba(255,255,255,.2)"}
  ];
  /* Public project address + publishable key (safe to share; the database rules protect the data). */
  const SB_URL="https://gmvlixcbauhoabzwcfkx.supabase.co",SB_KEY="sb_publishable_K276jok95ABWgy1W93jkgg_ksP147AE";

  const page=(location.pathname.split("/").pop()||"index.html").toLowerCase();
  const isHome=page===""||page==="index.html";
  const here=GAMES.find(g=>!g.soon&&g.href===page);
  window.CV_GAMES=GAMES;

  if(!document.querySelector('link[data-cv-font]')){
    const l=document.createElement("link");l.rel="stylesheet";l.dataset.cvFont="1";
    l.href="https://fonts.googleapis.com/css2?family=Pixelify+Sans:wght@500;700&display=swap";document.head.appendChild(l);
  }
  const css=`
  .cv{position:relative;z-index:5;display:flex;justify-content:center;padding:12px max(4vw,12px) 0}
  .cv-bar{display:flex;align-items:center;gap:6px;padding:6px;border-radius:18px;max-width:100%;
    background:linear-gradient(135deg,rgba(255,255,255,.11),rgba(255,255,255,.05));border:1px solid rgba(255,255,255,.16);
    -webkit-backdrop-filter:blur(16px) saturate(140%);backdrop-filter:blur(16px) saturate(140%);box-shadow:0 10px 40px rgba(0,0,0,.35),inset 0 1px 0 rgba(255,255,255,.12)}
  .cv-logo{font:700 14px/1 "Pixelify Sans",monospace;letter-spacing:.14em;color:#fff;padding:0 10px 0 8px;height:38px;display:flex;align-items:center;border-radius:12px;white-space:nowrap;text-decoration:none;opacity:.9;transition:background .25s}
  .cv-logo span{color:#FFD60A}
  .cv-logo:hover{background:rgba(255,255,255,.08);opacity:1}
  .cv-logo[aria-current]{opacity:1;background:rgba(255,214,10,.12);box-shadow:inset 0 0 0 1px rgba(255,214,10,.35)}
  .cv-tab{position:relative;display:flex;align-items:center;gap:8px;height:38px;padding:0 12px;border-radius:12px;color:#F5F5FA;text-decoration:none;
    border:1px solid transparent;transition:transform .25s cubic-bezier(.2,.8,.2,1),background .25s,border-color .25s,box-shadow .25s;white-space:nowrap}
  .cv-tab i{flex:none;width:12px;height:12px;border-radius:3px;background:var(--dot)}
  .cv-code{font:700 15px/1 "Pixelify Sans",monospace;letter-spacing:.08em}
  .cv-more{display:flex;flex-direction:column;justify-content:center;max-width:0;overflow:hidden;opacity:0;
    transition:max-width .35s cubic-bezier(.2,.8,.2,1),opacity .25s;line-height:1.1}
  .cv-more strong{font:700 13px "DM Sans",system-ui,sans-serif}
  .cv-more small{font:500 11px "DM Sans",system-ui,sans-serif;color:#B9B9C9}
  .cv-tab.cv-on,.cv-tab:focus-visible{transform:scale(1.08);background:rgba(255,255,255,.1);border-color:rgba(255,255,255,.2);box-shadow:0 0 26px var(--glow);z-index:2}
  .cv-tab.cv-on .cv-more,.cv-tab:focus-visible .cv-more{max-width:280px;opacity:1}
  .cv-tab[aria-current]{background:rgba(255,255,255,.14);border-color:rgba(255,255,255,.28);box-shadow:0 0 18px var(--glow)}
  .cv-tab.soon{opacity:.55;cursor:default}
  .cv-tab:focus-visible,.cv-logo:focus-visible{outline:2px solid #fff;outline-offset:2px}
  .cv-stats{position:absolute;right:max(2vw,14px);top:20px;display:flex;flex-direction:column;align-items:flex-end;gap:6px}
  .cv-live{display:none;align-items:center;gap:7px;padding:6px 10px;border-radius:10px;
    font:600 12px/1 "DM Sans",system-ui,sans-serif;color:#E9E9F2;background:rgba(0,0,0,.28);border:1px solid rgba(255,255,255,.12);
    -webkit-backdrop-filter:blur(10px);backdrop-filter:blur(10px);white-space:nowrap}
  .cv-live.on{display:flex}
  .cv-live b{font:700 12px/1 "DM Sans",system-ui,sans-serif;color:#fff;font-variant-numeric:tabular-nums}
  .cv-live em{font-style:normal;color:#9D9DB0}
  .cv-now .cv-pulse{background:#FF3B3B;box-shadow:0 0 0 0 rgba(255,59,59,.65);animation-name:cvR}
  @keyframes cvR{70%{box-shadow:0 0 0 7px rgba(255,59,59,0)}100%{box-shadow:0 0 0 0 rgba(255,59,59,0)}}
  .cv-pulse{width:8px;height:8px;border-radius:2px;background:#3DFF8A;box-shadow:0 0 0 0 rgba(61,255,138,.6);animation:cvP 2s infinite}
  @keyframes cvP{70%{box-shadow:0 0 0 7px rgba(61,255,138,0)}100%{box-shadow:0 0 0 0 rgba(61,255,138,0)}}
  @media (max-width:980px){.cv{flex-direction:column;align-items:center;gap:8px}.cv-stats{position:static;align-self:flex-end;flex-direction:row;flex-wrap:wrap;justify-content:flex-end}.cv-live{padding:5px 9px;font-size:11px}}
  @media (max-width:420px){.cv-bar{gap:2px;padding:4px}.cv-logo{font-size:10px;letter-spacing:.04em;padding:0 4px}.cv-tab{padding:0 6px;gap:5px;height:34px}.cv-tab i{width:10px;height:10px}.cv-code{font-size:13px;letter-spacing:.04em}}
  @media (max-width:350px){.cv-logo{display:none}}
  @media (prefers-reduced-motion:reduce){.cv-tab,.cv-more{transition:none}.cv-pulse{animation:none}}`;
  const st=document.createElement("style");st.textContent=css;document.head.appendChild(st);

  const nav=document.createElement("nav");nav.className="cv";nav.setAttribute("aria-label","Controversy games");
  nav.innerHTML=`<div class="cv-bar"><a class="cv-logo" href="./"${isHome?' aria-current="page"':""} title="Controversy home">CONTRO<span>V</span>ERSY</a>${GAMES.map(g=>{
    const inner=`<i></i><b class="cv-code">${g.code}</b><span class="cv-more"><strong>${g.name}</strong><small>${g.desc}</small></span>`;
    const style=`--dot:${g.dot};--glow:${g.glow}`;
    return g.soon?`<span class="cv-tab soon" style="${style}" tabindex="0" title="${g.name}">${inner}</span>`
      :`<a class="cv-tab" style="${style}" href="${g.href}"${g===here?' aria-current="page"':""}>${inner}</a>`}).join("")}</div>
    <div class="cv-stats"><div class="cv-live cv-now" id="cvNow"><span class="cv-pulse" aria-hidden="true"></span><span><b id="cvNowN">1</b> <span id="cvNowL">on now</span></span></div>
    <div class="cv-live" id="cvLive" role="status"><span class="cv-pulse" aria-hidden="true"></span><span><b id="cvToday">0</b> played today</span><em>·</em><span><b id="cvTotal">0</b> all-time</span></div></div>`;

  /* Grow on a real mouse or trackpad pointer (works on iPad with a trackpad too), never on a finger tap. */
  nav.querySelectorAll(".cv-tab").forEach(t=>{
    t.addEventListener("pointerenter",e=>{if(e.pointerType!=="touch")t.classList.add("cv-on")});
    t.addEventListener("pointerleave",()=>t.classList.remove("cv-on"));
  });
  const mount=()=>document.body.insertBefore(nav,document.body.firstChild);
  if(document.body)mount();else document.addEventListener("DOMContentLoaded",mount);

  /* Live counter: people who played this game today and all-time (on the home page: every game together). */
  const fmt=n=>n>=1e4?(n/1e3).toFixed(n>=1e5?0:1).replace(/\.0$/,"")+"k":Number(n).toLocaleString("en-GB");
  async function counts(){
    try{
      const r=await fetch(SB_URL+"/rest/v1/rpc/cv_counts",{method:"POST",headers:{apikey:SB_KEY,"Content-Type":"application/json"},body:"{}"});
      if(!r.ok)return;
      const rows=await r.json(),map={};
      (Array.isArray(rows)?rows:[]).forEach(x=>map[x.game]={today:+x.today||0,total:+x.total||0});
      window.CV_COUNTS=map;
      window.dispatchEvent(new CustomEvent("cv:counts",{detail:map}));
      const mine=map[here?here.code:"ALL"];
      if(mine){
        nav.querySelector("#cvToday").textContent=fmt(mine.today);
        nav.querySelector("#cvTotal").textContent=fmt(mine.total);
        const live=nav.querySelector("#cvLive");live.classList.add("on");
        live.setAttribute("aria-label",`${mine.today} people played ${here?here.name:"Controversy"} today, ${mine.total} all-time`);
      }
    }catch(e){}
  }
  window.CV_fmt=fmt;
  counts();setInterval(()=>{if(!document.hidden)counts()},60000);
  /* Games call this after someone answers so the number ticks up straight away. */
  window.CV_refresh=()=>setTimeout(counts,1200);

  /* Live "on now" counter (red dot): everyone with a Controversy page open and visible right now.
     Uses Supabase Realtime presence, so nothing is stored. One device counts once, even with several tabs. */
  (function livePresence(){
    let id;try{id=localStorage.getItem("cv_dev");if(!id){id=(crypto.randomUUID?crypto.randomUUID():String(Math.random()).slice(2)+Date.now());localStorage.setItem("cv_dev",id)}}catch(e){id=String(Math.random()).slice(2)}
    const me=here?here.code:"HOME";
    const show=state=>{
      const people=Object.values(state||{});
      const n=here?people.filter(metas=>metas.some(m=>m.g===me)).length:people.length;
      const box=nav.querySelector("#cvNow");
      nav.querySelector("#cvNowN").textContent=fmt(Math.max(1,n));
      nav.querySelector("#cvNowL").textContent=here?"playing now":"on now";
      box.setAttribute("aria-label",`${Math.max(1,n)} ${here?"playing "+here.name:"people on Controversy"} right now`);
      box.classList.add("on");
    };
    const lib=()=>new Promise((res,rej)=>{if(window.supabase&&window.supabase.createClient)return res();
      let s=document.querySelector('script[data-cv-sb]');
      if(!s){s=document.createElement("script");s.dataset.cvSb="1";s.src="https://cdn.jsdelivr.net/npm/@supabase/supabase-js@2.119.0/dist/umd/supabase.js";document.head.appendChild(s)}
      s.addEventListener("load",()=>res());s.addEventListener("error",rej)});
    async function go(){
      try{
        await lib();
        const sb=window.supabase.createClient(SB_URL,SB_KEY,{auth:{persistSession:false,autoRefreshToken:false,detectSessionInUrl:false,storageKey:"cv-live"}});
        const ch=sb.channel("cv-live",{config:{presence:{key:id}}});
        let tracked=false,away=null;
        const track=async()=>{if(!tracked){tracked=true;try{await ch.track({g:me})}catch(e){tracked=false}}};
        const untrack=async()=>{if(tracked){tracked=false;try{await ch.untrack()}catch(e){}}};
        ch.on("presence",{event:"sync"},()=>show(ch.presenceState()));
        ch.subscribe(st=>{if(st==="SUBSCRIBED"&&!document.hidden)track()});
        /* Only count people who are actually looking: drop out 30s after the tab is hidden, rejoin when back. */
        document.addEventListener("visibilitychange",()=>{clearTimeout(away);if(document.hidden)away=setTimeout(untrack,30000);else track()});
        window.CV_presence=ch;
      }catch(e){}
    }
    if(document.readyState==="complete")setTimeout(go,300);else addEventListener("load",()=>setTimeout(go,300));
    window.CV_showLive=show;
  })();

  /* Who's here? Reads the saved login on this device (shared by every page). */
  window.CV_account=()=>{try{const raw=localStorage.getItem("sb-gmvlixcbauhoabzwcfkx-auth-token");if(!raw)return{signedIn:false};
    const u=(JSON.parse(raw)||{}).user;return{signedIn:!!(u&&!u.is_anonymous&&u.email),email:u&&u.email||null}}catch(e){return{signedIn:false}}};
  const accountUrl=next=>"aod.html"+(next?"?next="+encodeURIComponent(next):"")+"#account";
  window.CV_accountUrl=accountUrl;

  /* "Guest or free account?" pop-up before a game starts. Shown to guests only, until they tick "don't ask again". */
  const SKIP="cv_skip_gate";
  const skipped=()=>{try{return localStorage.getItem(SKIP)==="1"}catch(e){return false}};
  const gcss=`
  .cvg{position:fixed;inset:0;z-index:50;display:grid;place-items:center;padding:16px;background:rgba(4,4,8,.62);-webkit-backdrop-filter:blur(6px);backdrop-filter:blur(6px);animation:cvgF .2s ease both}
  .cvg[hidden]{display:none}
  .cvg-box{width:min(420px,100%);padding:26px 22px 20px;border-radius:24px;color:#F7F6FB;font:16px/1.5 "DM Sans",system-ui,sans-serif;
    background:linear-gradient(150deg,rgba(40,38,52,.96),rgba(18,17,24,.97));border:1px solid rgba(255,255,255,.18);box-shadow:0 30px 90px rgba(0,0,0,.6),0 0 60px var(--g,rgba(255,214,10,.2));animation:cvgU .3s cubic-bezier(.2,1.2,.4,1) both}
  .cvg-code{display:inline-flex;align-items:center;gap:8px;font:700 13px/1 "Pixelify Sans",monospace;letter-spacing:.16em;padding:6px 10px;border-radius:9px;background:rgba(255,255,255,.1)}
  .cvg-code i{width:11px;height:11px;border-radius:3px;background:var(--d)}
  .cvg h2{font:700 28px/1.1 "Pixelify Sans",monospace;margin:14px 0 6px}
  .cvg p{margin:0 0 16px;color:#C9C7D6;font-size:15px}
  .cvg-opt{display:flex;flex-direction:column;align-items:flex-start;gap:2px;width:100%;text-align:left;padding:14px 16px;margin-top:10px;border-radius:16px;border:1px solid rgba(255,255,255,.18);background:rgba(255,255,255,.06);color:#fff;font:inherit;cursor:pointer;text-decoration:none}
  .cvg-opt b{font:700 17px "DM Sans",system-ui,sans-serif}
  .cvg-opt small{font-size:13px;color:#BDBBCB}
  .cvg-opt.main{background:#FFD60A;border-color:transparent;color:#1A1500}
  .cvg-opt.main small{color:#4A3F00}
  .cvg-opt:hover{filter:brightness(1.08)}
  .cvg-skip{display:flex;align-items:center;gap:8px;margin-top:14px;font-size:13px;color:#A9A7B8;cursor:pointer}
  .cvg-skip input{width:18px;height:18px;accent-color:#FFD60A}
  .cvg-x{float:right;width:36px;height:36px;margin:-10px -6px 0 0;border:0;border-radius:10px;background:rgba(255,255,255,.08);color:#fff;font-size:22px;cursor:pointer}
  @keyframes cvgF{from{opacity:0}}@keyframes cvgU{from{opacity:0;transform:translateY(20px) scale(.97)}}
  @media (prefers-reduced-motion:reduce){.cvg,.cvg-box{animation:none}}`;
  let gateEl=null,lastFocus=null;
  function closeGate(){if(gateEl){gateEl.hidden=true;if(lastFocus)lastFocus.focus()}}
  window.CV_gate=(g)=>{
    if(!gateEl){const s2=document.createElement("style");s2.textContent=gcss;document.head.appendChild(s2);
      gateEl=document.createElement("div");gateEl.className="cvg";gateEl.hidden=true;document.body.appendChild(gateEl);
      gateEl.addEventListener("click",e=>{if(e.target===gateEl)closeGate()});
      document.addEventListener("keydown",e=>{if(e.key==="Escape"&&gateEl&&!gateEl.hidden)closeGate()})}
    lastFocus=document.activeElement;
    gateEl.style.setProperty("--g",g.glow);gateEl.style.setProperty("--d",g.dot);
    gateEl.innerHTML=`<div class="cvg-box" role="dialog" aria-modal="true" aria-labelledby="cvgT">
      <button class="cvg-x" type="button" aria-label="Close">×</button>
      <span class="cvg-code"><i></i>${g.code}</span>
      <h2 id="cvgT">${g.name}</h2>
      <p>How do you want to play?</p>
      <a class="cvg-opt main" href="${accountUrl(g.href==="aod.html"?"":g.href)}"><b>Make a free account</b><small>Keep your streak and scores on any phone or laptop.</small></a>
      <a class="cvg-opt" href="${g.href}" data-guest><b>Play as a guest</b><small>Jump straight in. Saved on this device only.</small></a>
      <label class="cvg-skip"><input type="checkbox" id="cvgSkip"> Don’t ask me again on this device</label></div>`;
    const rem=()=>{try{if(gateEl.querySelector("#cvgSkip").checked)localStorage.setItem(SKIP,"1")}catch(e){}};
    gateEl.querySelectorAll("a").forEach(a=>a.addEventListener("click",rem));
    gateEl.querySelector(".cvg-x").onclick=closeGate;
    gateEl.hidden=false;gateEl.querySelector(".cvg-opt.main").focus();
  };
  /* Any link to a game (tab bar or home rows) goes through the pop-up first. */
  document.addEventListener("click",e=>{
    if(e.defaultPrevented||e.button!==0||e.metaKey||e.ctrlKey||e.shiftKey||e.altKey)return;
    const a=e.target.closest&&e.target.closest("a[href]");if(!a||a.closest(".cvg"))return;
    const href=a.getAttribute("href");const g=GAMES.find(x=>!x.soon&&x.href===href);
    if(!g||g===here||skipped()||window.CV_account().signedIn)return;
    e.preventDefault();window.CV_gate(g);
  });
})();
