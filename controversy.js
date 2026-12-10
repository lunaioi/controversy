/* Controversy: the tab bar and live player counter shared by every page.
   To add a new game, add one line to GAMES below and give the page <script src="controversy.js"></script>. */
(function(){
  const GAMES=[
    {code:"AOD",name:"Argument of the Day",desc:"Pick a side. See who agrees.",href:"aod.html",dot:"conic-gradient(#FF3B1F 0 50%,#2F5BFF 0 100%)",glow:"rgba(176,60,255,.55)"},
    {code:"ROR",name:"Read the Room",desc:"Slide your answer. See where everyone landed.",href:"ror.html",dot:"#FFD60A",glow:"rgba(255,214,10,.55)"},
    {code:"OTM",name:"Off the Map",desc:"5 facts. 1 mystery country. 3 minutes.",href:"otm.html",dot:"radial-gradient(circle at 35% 30%,#7FD8FF,#2E8BFF 55%,#0A2A5C)",glow:"rgba(46,139,255,.6)"},
    {code:"WST",name:"Who Silenced Them?",desc:"A new murder every day. 8 minutes to name the killer.",href:"wst.html",dot:"radial-gradient(circle at 35% 30%,#FF9A7A,#E0453A 55%,#4A0F0A)",glow:"rgba(224,69,58,.55)"},
    {code:"ENC",name:"Encrypted",desc:"A secret message. No key. 30 seconds.",href:"enc.html",dot:"radial-gradient(circle at 35% 30%,#B8FFD6,#39FF88 50%,#0A3A1E)",glow:"rgba(57,255,136,.5)"},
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
  .cv-row{position:absolute;left:max(2vw,14px);right:max(2vw,14px);top:20px;display:flex;justify-content:space-between;align-items:flex-start;gap:10px;pointer-events:none}
  .cv-row>*{pointer-events:auto}
  .cv-stats{display:flex;flex-direction:column;align-items:flex-end;gap:6px}
  .cv-lb{display:inline-flex;align-items:center;gap:10px;height:48px;padding:0 20px;color:#fff;text-decoration:none;font:700 17px/1 "Pixelify Sans",monospace;letter-spacing:.1em;text-transform:uppercase;
    background:linear-gradient(140deg,rgba(255,255,255,.17),rgba(255,255,255,.05));-webkit-backdrop-filter:blur(14px) saturate(150%);backdrop-filter:blur(14px) saturate(150%);box-shadow:inset 0 0 0 1.5px rgba(255,255,255,.28),inset 0 1px 0 rgba(255,255,255,.4),0 8px 24px rgba(0,0,0,.3);text-shadow:0 1px 2px rgba(0,0,0,.35);clip-path:polygon(0 6px,6px 6px,6px 0,calc(100% - 6px) 0,calc(100% - 6px) 6px,100% 6px,100% calc(100% - 6px),calc(100% - 6px) calc(100% - 6px),calc(100% - 6px) 100%,6px 100%,6px calc(100% - 6px),0 calc(100% - 6px));transition:transform .15s}
  .cv-lb:hover{transform:translateY(-2px)}.cv-lb:active{transform:translateY(2px)}
  .cv-lb[aria-current]{background:linear-gradient(140deg,rgba(255,255,255,.3),rgba(255,255,255,.12))}
  .cv-lb svg{width:22px;height:22px;flex:none}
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
  @media (max-width:980px){.cv{flex-direction:column;align-items:center;gap:8px}.cv-row{position:static;width:100%;align-items:center}.cv-lb{height:34px;padding:0 11px;font-size:12px}.cv-stats{flex-direction:row;flex-wrap:wrap;justify-content:flex-end}.cv-live{padding:5px 9px;font-size:11px}}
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
    <div class="cv-row"><a class="cv-lb" href="leaderboard.html"${page==="leaderboard.html"?' aria-current="page"':""}><svg viewBox="0 0 9 9" shape-rendering="crispEdges" aria-hidden="true"><path fill="currentColor" d="M1 0h7v1h1v2H8v1H7v1H6v1H5v1h2v2H2V7h2V6H3V5H2V4H1V3H0V1h1zM1 1v2h1V1zm6 0v2h1V1z"/></svg>Leaderboard</a>
    <div class="cv-stats"><div class="cv-live cv-now" id="cvNow"><span class="cv-pulse" aria-hidden="true"></span><span><b id="cvNowN">1</b> <span id="cvNowL">on now</span></span></div>
    <div class="cv-live" id="cvLive" role="status"><span class="cv-pulse" aria-hidden="true"></span><span><b id="cvToday">0</b> played today</span><em>·</em><span><b id="cvTotal">0</b> all-time</span></div></div></div>`;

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
  window.CV_refresh=()=>{setTimeout(counts,1200);setTimeout(()=>window.CV_loadMe&&CV_loadMe(),1600)};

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
      <a class="cvg-opt main" href="${accountUrl(g.href==="aod.html"?"":g.href)}"><b>Make a free account</b><small>Earn points, level up and get on the leaderboard.</small></a>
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
  /* ── Leaderboard: points, levels, usernames ──────────────────────────────────────
     Only accounts with a username get points. The server works every point out itself (leaderboard.sql).
     Level 1 → 2 needs 300 points, and every level after needs 500 more than the one before. */
  const LV={
    need:L=>300+500*(L-1),
    of(p){let L=1,t=0;while(L<1000&&p>=t+LV.need(L)){t+=LV.need(L);L++}return{L,base:t,next:L<1000?t+LV.need(L):null}},
    title(L){return L>=1000?"Seek Help (Affectionately)":L>=500?"Final Boss Of The Group Chat":L>=200?"Hasn’t Seen Daylight":L>=100?"Legally Required To Go Outside":L>=75?"Needs A Hobby (This Is It)":L>=50?"Unemployed Behaviour":L>=40?"Menace To Society":L>=30?"Socially Questionable":L>=20?"Main Character (Self-Appointed)":L>=15?"Wikipedia Speedrunner":L>=10?"Argues With Strangers":
      ["","Fresh Meat","Mildly Opinionated","Group Chat Lurker","Certified Yapper","Professional Overthinker","Comment Section Warrior","Chronically Online","Touch Grass Candidate","Unpaid Debate Intern"][L]}
  };
  window.CV_level=LV;
  const esc=t=>String(t).replace(/[&<>"']/g,c=>({"&":"&amp;","<":"&lt;",">":"&gt;",'"':"&quot;","'":"&#39;"}[c]));
  const lcss=`
  .cv-lvl{position:fixed;left:max(12px,env(safe-area-inset-left));bottom:max(12px,env(safe-area-inset-bottom));z-index:40;display:flex;align-items:center;gap:12px;padding:10px 18px 10px 10px;border:0;color:#fff;cursor:pointer;
    font:700 16px/1 "Pixelify Sans",monospace;letter-spacing:.06em;background:linear-gradient(140deg,rgba(255,255,255,.15),rgba(255,255,255,.05));-webkit-backdrop-filter:blur(14px) saturate(150%);backdrop-filter:blur(14px) saturate(150%);box-shadow:inset 0 0 0 1.5px rgba(255,255,255,.28),inset 0 1px 0 rgba(255,255,255,.4),0 8px 24px rgba(0,0,0,.3);
    clip-path:polygon(0 6px,6px 6px,6px 0,calc(100% - 6px) 0,calc(100% - 6px) 6px,100% 6px,100% calc(100% - 6px),calc(100% - 6px) calc(100% - 6px),calc(100% - 6px) 100%,6px 100%,6px calc(100% - 6px),0 calc(100% - 6px))}
  .cv-lvl[hidden],body.cv-playing .cv-lvl{display:none}
  .cv-lvl b{display:grid;place-items:center;min-width:46px;height:42px;padding:0 8px;font-size:22px!important;background:rgba(255,255,255,.16);box-shadow:inset 0 0 0 1.5px rgba(255,255,255,.3);color:#fff;font:700 16px/1 "PxNum","Pixelify Sans",monospace}
  .cv-lvl span{display:flex;flex-direction:column;gap:4px;align-items:flex-start}
  .cv-lvl small{font:700 12px/1 "Pixelify Sans",monospace;letter-spacing:.12em;color:#C9C7D6}
  .cv-lvl i{display:block;width:100px;height:7px;background:rgba(255,255,255,.18)}
  .cv-lvl i em{display:block;height:100%;background:rgba(255,255,255,.9)}
  .cv-pop{position:fixed;left:max(12px,env(safe-area-inset-left));bottom:calc(max(12px,env(safe-area-inset-bottom)) + 74px);z-index:41;width:min(300px,calc(100vw - 24px));padding:18px;color:#F7F6FB;font:15px/1.4 "DM Sans",system-ui,sans-serif;
    background:linear-gradient(150deg,rgba(40,38,52,.97),rgba(18,17,24,.98));box-shadow:inset 0 0 0 2px rgba(255,214,10,.55),0 24px 60px rgba(0,0,0,.55);animation:cvUp .25s cubic-bezier(.2,1.2,.4,1) both;
    clip-path:polygon(0 10px,5px 10px,5px 5px,10px 5px,10px 0,calc(100% - 10px) 0,calc(100% - 10px) 5px,calc(100% - 5px) 5px,calc(100% - 5px) 10px,100% 10px,100% calc(100% - 10px),calc(100% - 5px) calc(100% - 10px),calc(100% - 5px) calc(100% - 5px),calc(100% - 10px) calc(100% - 5px),calc(100% - 10px) 100%,10px 100%,10px calc(100% - 5px),5px calc(100% - 5px),5px calc(100% - 10px),0 calc(100% - 10px))}
  .cv-pop[hidden]{display:none}
  .cv-pop h3{margin:0;font:700 24px/1.1 "Pixelify Sans",monospace}
  .cv-pop .t{color:#FFD60A;font-weight:700;margin:4px 0 12px}
  .cv-pop .bar{height:14px;background:rgba(255,255,255,.12);margin:8px 0 6px}
  .cv-pop .bar em{display:block;height:100%;background:linear-gradient(90deg,#FFB400,#FFD60A)}
  .cv-pop p{margin:0;color:#C9C7D6;font-size:14px}
  .cv-pop p b{color:#fff}
  .cv-pop a{display:inline-block;margin-top:12px;color:#FFD60A;font:700 14px "Pixelify Sans",monospace;letter-spacing:.06em;text-decoration:none}
  .cv-toast{position:fixed;left:50%;bottom:max(80px,calc(env(safe-area-inset-bottom) + 70px));z-index:60;transform:translateX(-50%);padding:12px 18px;white-space:nowrap;color:#1A1500;font:700 18px/1 "Pixelify Sans",monospace;letter-spacing:.04em;
    background:#FFD60A;box-shadow:0 6px 0 #B38F00,0 0 40px rgba(255,214,10,.5);animation:cvToast 3.2s ease both;pointer-events:none}
  .cv-toast small{font:700 13px "DM Sans",sans-serif;letter-spacing:0;margin-left:8px;opacity:.75}
  @keyframes cvToast{0%{opacity:0;transform:translate(-50%,30px) scale(.8)}10%{opacity:1;transform:translate(-50%,0) scale(1.08)}16%{transform:translate(-50%,0) scale(1)}85%{opacity:1}100%{opacity:0;transform:translate(-50%,-20px)}}
  @keyframes cvUp{from{opacity:0;transform:translateY(14px)}}
  .cvl{position:fixed;inset:0;z-index:70;display:grid;place-items:center;padding:16px;background:rgba(4,4,8,.7);-webkit-backdrop-filter:blur(6px);backdrop-filter:blur(6px);animation:cvgF .25s both}
  .cvl-box{position:relative;width:min(400px,100%);padding:30px 22px 22px;text-align:center;color:#fff;font:16px/1.4 "DM Sans",system-ui,sans-serif;background:linear-gradient(150deg,rgba(48,40,10,.97),rgba(18,17,24,.98));
    box-shadow:inset 0 0 0 3px #FFD60A,0 0 80px rgba(255,214,10,.45);animation:cvPop .5s cubic-bezier(.2,1.5,.4,1) both}
  .cvl-box .up{font:700 16px "Pixelify Sans",monospace;letter-spacing:.3em;color:#FFE97A}
  .cvl-box .n{font:700 110px/1 "PxNum","Pixelify Sans",monospace;color:#FFD60A;text-shadow:6px 6px 0 rgba(255,122,28,.6),0 0 40px rgba(255,214,10,.7);margin:10px 0 4px}
  .cvl-box .tt{font:700 24px/1.2 "Pixelify Sans",monospace}
  .cvl-box p{color:#D9D6C4;margin:10px 0 18px;font-size:15px}
  .cvl-box button{width:100%;min-height:54px;border:0;background:#FFD60A;color:#1A1500;font:700 20px "Pixelify Sans",monospace;letter-spacing:.06em;cursor:pointer;box-shadow:0 5px 0 #B38F00}
  .cvl-bit{position:fixed;width:10px;height:10px;z-index:71;pointer-events:none;animation:cvBit 1.4s steps(12) forwards}
  @keyframes cvBit{to{transform:translate(var(--dx),var(--dy)) rotate(200deg);opacity:0}}
  @keyframes cvPop{from{opacity:0;transform:scale(.6)}}
  .cvg-in{width:100%;min-height:54px;margin:4px 0 6px;padding:0 14px;border:0;border-radius:12px;background:rgba(0,0,0,.35);box-shadow:inset 0 0 0 2px rgba(255,255,255,.2);color:#fff;font:700 22px "Pixelify Sans",monospace;letter-spacing:.06em;outline:none}
  .cvg-in:focus{box-shadow:inset 0 0 0 2px #FFD60A}
  .cvg-err{min-height:20px;font-size:14px;color:#FFB3BA}
  .cvg-go{width:100%;margin-top:8px;min-height:54px;border:0;border-radius:14px;background:#FFD60A;color:#1A1500;font:700 18px "DM Sans",sans-serif;cursor:pointer}
  .cvg-go:disabled{opacity:.6}
  .cvg-later{display:block;margin:12px auto 0;border:0;background:none;color:#A9A7B8;font:600 14px "DM Sans",sans-serif;text-decoration:underline;cursor:pointer}
  @media (max-width:600px){.cv-lvl{gap:9px;padding:7px 13px 7px 8px;font-size:14px}.cv-lvl b{min-width:36px;height:32px;font-size:17px!important}.cv-lvl small{font-size:10px}.cv-lvl i{width:72px;height:5px}}
  @media (prefers-reduced-motion:reduce){.cv-toast,.cv-pop,.cvl,.cvl-box,.cvl-bit{animation:none!important}}`;
  const ls=document.createElement("style");ls.textContent=lcss;document.head.appendChild(ls);

  const SB_LIB="https://cdn.jsdelivr.net/npm/@supabase/supabase-js@2.119.0/dist/umd/supabase.js";
  const loadLib=()=>new Promise((res,rej)=>{if(window.supabase&&window.supabase.createClient)return res();
    let s=document.querySelector('script[data-cv-sb]');if(!s){s=document.createElement("script");s.dataset.cvSb="1";s.src=SB_LIB;document.head.appendChild(s)}
    s.addEventListener("load",()=>res());s.addEventListener("error",rej)});
  let sbc=null;
  async function client(){if(!sbc){await loadLib();sbc=window.supabase.createClient(SB_URL,SB_KEY,{auth:{persistSession:true,autoRefreshToken:false,detectSessionInUrl:false}})}return sbc}
  window.CV_client=client;
  const LS={get(k){try{return JSON.parse(localStorage.getItem(k))}catch(e){return null}},set(k,v){try{localStorage.setItem(k,JSON.stringify(v))}catch(e){}}};

  let me=null,asked=false,bonusNote="";
  const badge=document.createElement("button");badge.type="button";badge.className="cv-lvl";badge.hidden=true;badge.setAttribute("aria-haspopup","dialog");
  const pop=document.createElement("div");pop.className="cv-pop";pop.hidden=true;pop.setAttribute("role","dialog");pop.setAttribute("aria-label","Your level");
  const mountL=()=>{document.body.appendChild(badge);document.body.appendChild(pop)};
  if(document.body)mountL();else document.addEventListener("DOMContentLoaded",mountL);
  function paintBadge(){
    if(!me){badge.hidden=true;pop.hidden=true;return}
    const v=LV.of(me.points),pct=v.next?Math.round((me.points-v.base)/(v.next-v.base)*100):100;
    badge.innerHTML=`<b>${v.L}</b><span><small>LEVEL</small><i><em style="width:${pct}%"></em></i></span>`;
    badge.setAttribute("aria-label",`Level ${v.L}. Tap to see your points`);badge.hidden=false;
    pop.innerHTML=`<h3>Level ${v.L}</h3><div class="t">${esc(LV.title(v.L))}</div>
      <div class="bar"><em style="width:${pct}%"></em></div>
      <p>${v.next?`<b>${fmt(v.next-me.points)}</b> points to Level ${v.L+1}`:"You maxed out. Seriously, go outside."}</p>
      <p style="margin-top:6px"><b>${esc(me.username)}</b> · ${fmt(me.points)} pts · #${fmt(me.rnk)} of ${fmt(me.players)}</p>
      <a href="leaderboard.html">See the leaderboard ▸</a>`;
  }
  badge.addEventListener("click",e=>{e.stopPropagation();pop.hidden=!pop.hidden});
  document.addEventListener("click",e=>{if(!pop.hidden&&!pop.contains(e.target))pop.hidden=true});
  document.addEventListener("keydown",e=>{if(e.key==="Escape")pop.hidden=true});

  function toast(n,note){const t=document.createElement("div");t.className="cv-toast";t.setAttribute("role","status");t.innerHTML=`+${fmt(n)} points${note?`<small>${esc(note)}</small>`:""}`;document.body.appendChild(t);setTimeout(()=>t.remove(),3300)}
  function levelUp(L){
    const o=document.createElement("div");o.className="cvl";const v=LV.of(me.points);
    o.innerHTML=`<div class="cvl-box" role="dialog" aria-modal="true" aria-label="Level up"><div class="up">NEXT LEVEL</div><div class="n">${L}</div><div class="tt">${esc(LV.title(L))}</div>
      <p>${v.next?`${fmt(v.next-me.points)} points to Level ${L+1}. No pressure.`:"That’s the top. There is nothing left. Go outside."}</p><button type="button">Let’s go</button></div>`;
    document.body.appendChild(o);const close=()=>o.remove();o.querySelector("button").onclick=close;o.addEventListener("click",e=>{if(e.target===o)close()});o.querySelector("button").focus();
    if(!matchMedia("(prefers-reduced-motion: reduce)").matches){const cols=["#FFD60A","#FF3B1F","#2F5BFF","#fff","#5CE1FF"];
      for(let i=0;i<60;i++){const b=document.createElement("i");b.className="cvl-bit";const a=Math.random()*Math.PI*2,d=120+Math.random()*320;
        b.style.left=innerWidth/2+"px";b.style.top=innerHeight/2+"px";b.style.background=cols[i%5];b.style.setProperty("--dx",Math.cos(a)*d+"px");b.style.setProperty("--dy",Math.sin(a)*d+"px");document.body.appendChild(b);setTimeout(()=>b.remove(),1500)}}
    try{const ac=new (window.AudioContext||window.webkitAudioContext)();[523,659,784,1047,1319,1568].forEach((f,i)=>{const t=ac.currentTime+i*.08,o2=ac.createOscillator(),g=ac.createGain();o2.type="square";o2.frequency.value=f;g.gain.setValueAtTime(.05,t);g.gain.exponentialRampToValueAtTime(.0001,t+.15);o2.connect(g).connect(ac.destination);o2.start(t);o2.stop(t+.16)})}catch(e){}
  }

  /* Ask a signed-in player with no username to pick one (once per page). */
  function askName(){
    if(asked||document.querySelector(".cvg:not([hidden])"))return;asked=true;
    if(!document.querySelector("style[data-cvg]")){const s2=document.createElement("style");s2.dataset.cvg="1";s2.textContent=gcss;document.head.appendChild(s2)}
    const o=document.createElement("div");o.className="cvg";o.style.setProperty("--g","rgba(255,214,10,.3)");o.style.setProperty("--d","#FFD60A");
    o.innerHTML=`<form class="cvg-box" role="dialog" aria-modal="true" aria-labelledby="cvnT" novalidate>
      <span class="cvg-code"><i></i>LEADERBOARD</span><h2 id="cvnT">Pick your username</h2>
      <p>This is how everyone sees you on the leaderboard. Letters only, 3 to 15 of them. Choose wisely: <b style="color:#fff">you can never change it.</b></p>
      <input class="cvg-in" id="cvnIn" maxlength="15" autocomplete="off" autocapitalize="off" spellcheck="false" placeholder="e.g. Ozzy" aria-describedby="cvnErr">
      <div class="cvg-err" id="cvnErr" aria-live="polite"></div>
      <button class="cvg-go" type="submit">Claim it · +10 points</button><button class="cvg-later" type="button">Later</button></form>`;
    document.body.appendChild(o);const f=o.querySelector("form"),inp=o.querySelector("#cvnIn"),err=o.querySelector("#cvnErr"),go=o.querySelector(".cvg-go");
    inp.addEventListener("input",()=>{const v=inp.value.replace(/[^A-Za-z]/g,"");if(v!==inp.value){inp.value=v;err.textContent="Letters only. No numbers, spaces or symbols."}else err.textContent=""});
    o.querySelector(".cvg-later").onclick=()=>o.remove();
    f.onsubmit=async e=>{e.preventDefault();const n=inp.value.trim();
      if(!/^[A-Za-z]{3,15}$/.test(n)){err.textContent="Letters only, 3 to 15 of them.";return}
      go.disabled=true;go.textContent="Checking…";
      try{const sb=await client();const {data,error}=await sb.rpc("lb_claim",{name:n});if(error)throw error;
        const msg={ok:"",taken:"Someone already took that one. Be more original.",rude:"Nice try. Pick something your nan could read.",letters:"Letters only, 3 to 15 of them.",already:"",account:"You need a free account first.",signin:"You need to sign in first."}[data];
        if(data==="ok"||data==="already"){o.remove();bonusNote="welcome bonus";await loadMe(true)}else{err.textContent=msg||"That didn’t work. Try again.";go.disabled=false;go.textContent="Claim it · +10 points"}
      }catch(x){err.textContent="Couldn’t reach the server. Try again.";go.disabled=false;go.textContent="Claim it · +10 points"}};
    setTimeout(()=>inp.focus(),50);
  }
  window.CV_askName=()=>{asked=false;askName()};

  /* Load my points. Shows "+N points" when they go up, and the level-up party when the level does. */
  let loading=null;
  async function loadMe(fresh){
    if(loading)return loading;
    loading=(async()=>{try{
      if(!window.CV_account().signedIn){me=null;paintBadge();return null}
      const sb=await client();const {data:{session}}=await sb.auth.getSession();
      if(!session||session.user.is_anonymous){me=null;paintBadge();return null}
      const {data,error}=await sb.rpc("lb_me");if(error)return me;
      const r=data&&data[0];
      if(!r){me=null;paintBadge();askName();return null}
      me={username:r.username,points:+r.points,rnk:+r.rnk,players:+r.players,shared:!!r.shared};
      const key="cv_lvl_"+session.user.id,old=LS.get(key),L=LV.of(me.points).L;
      if(old&&me.points>old.p){toast(me.points-old.p,bonusNote);if(L>old.L)setTimeout(()=>levelUp(L),900)}
      else if(!old&&fresh){toast(me.points,bonusNote||"")}
      bonusNote="";LS.set(key,{p:me.points,L});paintBadge();
      window.dispatchEvent(new CustomEvent("cv:me",{detail:me}));return me;
    }catch(e){return me}finally{loading=null}})();
    return loading;
  }
  window.CV_loadMe=loadMe;window.CV_me=()=>me;
  let wasIn=window.CV_account().signedIn;
  const startL=()=>setTimeout(()=>loadMe(),700);
  if(document.readyState==="complete")startL();else addEventListener("load",startL);
  setInterval(()=>{const s=window.CV_account().signedIn;if(s!==wasIn){wasIn=s;asked=false;loadMe()}},3000);
  document.addEventListener("visibilitychange",()=>{if(!document.hidden)loadMe()});

  /* One-time +50 bonus for the first time you tap any share or copy button. */
  const SHARE_IDS=new Set(["capBtn","cardBtn","copyCap","saveCard","typeCard","shareType","copyBtn","shareBtn"]);
  document.addEventListener("click",async e=>{
    const b=e.target.closest&&e.target.closest("button,a");if(!b||!(SHARE_IDS.has(b.id)||b.hasAttribute("data-cv-share")))return;
    if(!me||me.shared)return;me.shared=true;
    try{const sb=await client();const {data}=await sb.rpc("lb_shared");if(data){bonusNote="one-time share bonus";loadMe()}}catch(x){me.shared=false}
  });
})();
