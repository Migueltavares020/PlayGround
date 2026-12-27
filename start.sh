#!/usr/bin/env bash
set -euo pipefail

PROJECT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd "$PROJECT_DIR"
PORT="${PORT:-3000}"
[[ "$PORT" =~ ^[0-9]+$ ]] && (( PORT > 0 && PORT < 65536 )) || { echo "Invalid PORT: $PORT" >&2; exit 1; }
export PORT

run() { /usr/bin/time -p "$@"; }

if [[ -f package.json ]]; then
  if [[ -f package-lock.json ]]; then
    run npm ci --no-audit --no-fund
  else
    run npm install --no-audit --no-fund
  fi
  if node -e 'process.exit(require("./package.json").scripts?.build ? 0 : 1)'; then
    run npm run build
  fi
  if [[ -f dist/index.html ]]; then
    STATIC_DIR="$PROJECT_DIR/dist"
  elif [[ -f build/index.html ]]; then
    STATIC_DIR="$PROJECT_DIR/build"
  elif [[ -f index.html ]]; then
    STATIC_DIR="$PROJECT_DIR"
  else
    echo 'Build completed, but no static index.html was found in dist/, build/, or the project root.' >&2
    exit 1
  fi
elif [[ -f dist/index.html ]]; then
  STATIC_DIR="$PROJECT_DIR/dist"
elif [[ -f index.html ]]; then
  STATIC_DIR="$PROJECT_DIR"
else
  # This repository has no app package or checked-in entry point yet. Produce a
  # small self-contained playable football prototype as the static build.
  STATIC_DIR="$PROJECT_DIR/dist"
  run mkdir -p "$STATIC_DIR"
  run tee "$STATIC_DIR/index.html" >/dev/null <<'HTML'
<!doctype html>
<html lang="en">
<head>
<meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1,viewport-fit=cover"><meta name="theme-color" content="#071510"><title>Touchline — Matchday</title>
<style>
:root{color-scheme:dark;--ink:#f4f6ef;--muted:#93a69a;--lime:#c8f36a;--line:#25372e;font-family:Inter,ui-sans-serif,system-ui,-apple-system,Segoe UI,sans-serif}*{box-sizing:border-box}body{margin:0;min-height:100vh;background:radial-gradient(ellipse at 50% -20%,#284b39 0,#101f18 42%,#07100c 78%);color:var(--ink)}.shell{width:min(1200px,100%);margin:auto;padding:28px 36px 30px}.top{height:42px;display:flex;align-items:center;justify-content:space-between;margin-bottom:28px}.brand{display:flex;gap:11px;align-items:center;font-size:13px;font-weight:800;letter-spacing:.2em}.crest{height:30px;width:30px;border:1px solid #789565;border-radius:9px;display:grid;place-items:center;color:var(--lime);font-size:15px}.live{color:#c1cebf;font-size:10px;letter-spacing:.16em;font-weight:750}.live i{display:inline-block;width:7px;height:7px;border-radius:50%;background:#c8f36a;margin:0 8px 1px 0;box-shadow:0 0 12px #c8f36a}.heading{display:flex;justify-content:space-between;align-items:end;margin:0 0 19px}.eyebrow{font-size:10px;letter-spacing:.22em;color:var(--lime);font-weight:800}.heading h1{font-size:clamp(23px,3vw,34px);line-height:1;margin:9px 0 0;letter-spacing:-.045em}.fixture{display:flex;align-items:center;gap:14px;color:#c5d0c6;font-size:12px;font-weight:700}.fixture b{font-size:11px;color:#708274}.match{border:1px solid #34463a;background:#0b1711;border-radius:15px;overflow:hidden;box-shadow:0 24px 80px #0008}.scorebar{height:70px;display:flex;align-items:center;justify-content:center;gap:24px;border-bottom:1px solid var(--line);background:linear-gradient(90deg,#0b1711,#101e16,#0b1711)}.team{display:flex;align-items:center;gap:10px;font-size:12px;font-weight:800;letter-spacing:.06em}.badge{width:30px;height:30px;display:grid;place-items:center;border-radius:9px;font-size:10px;background:#d9e8d1;color:#203a28}.badge.away{background:#242d83;color:white}.score{font-variant-numeric:tabular-nums;font-weight:850;font-size:25px;letter-spacing:.09em}.clock{padding:7px 10px;border:1px solid #34463a;border-radius:7px;color:var(--lime);font-size:11px;font-weight:800;font-variant-numeric:tabular-nums}.stadium{position:relative;padding:16px;background:linear-gradient(#14231b,#0d1a13)}canvas{display:block;width:100%;height:auto;aspect-ratio:16/8.1;border-radius:8px;background:#357a45;touch-action:none}.overlay{position:absolute;inset:16px;display:grid;place-items:center;pointer-events:none}.startcard{pointer-events:auto;text-align:center;padding:20px 24px;border:1px solid #ffffff36;border-radius:14px;background:#08140fd9;backdrop-filter:blur(8px);box-shadow:0 14px 40px #0006;transition:.25s}.startcard.hidden{opacity:0;transform:translateY(8px);pointer-events:none}.startcard .tag{font-size:9px;color:var(--lime);letter-spacing:.2em;font-weight:850}.startcard h2{font-size:20px;margin:9px 0 5px;letter-spacing:-.03em}.startcard p{font-size:11px;color:#b5c3b6;margin:0 0 14px}.startbtn{border:0;border-radius:8px;background:var(--lime);color:#182416;padding:11px 18px;font-size:10px;font-weight:900;letter-spacing:.12em;cursor:pointer}.startbtn:hover{background:#dcff9a;transform:translateY(-1px)}.footer{height:58px;display:flex;align-items:center;justify-content:space-between;padding:0 4px;color:#8da094;font-size:10px;letter-spacing:.06em}.hint strong{color:#cad6ca}.controls{display:none;gap:10px;align-items:center}.controls button{height:44px;width:48px;border:1px solid #708274;border-radius:12px;color:#fff;background:#14241a;touch-action:none;font-size:17px}.controls .kick{width:72px;color:#17220f;background:var(--lime);font-size:10px;font-weight:900;letter-spacing:.08em}.status{color:var(--lime);font-size:10px;font-weight:750}@media(max-width:700px){.shell{padding:17px 13px 22px}.top{margin-bottom:20px}.heading{align-items:flex-start;gap:12px;flex-direction:column}.fixture{font-size:10px}.scorebar{height:60px;gap:12px}.team{font-size:10px;gap:6px}.badge{width:25px;height:25px}.score{font-size:21px}.stadium{padding:7px}.overlay{inset:7px}.startcard{padding:14px 15px}.startcard h2{font-size:16px}.startcard p{font-size:10px}.footer{height:auto;min-height:64px;gap:12px;align-items:center}.hint{max-width:48%;line-height:1.55}.controls{display:flex}.clock{padding:6px 7px;font-size:10px}}
</style>
</head>
<body><main class="shell"><header class="top"><div class="brand"><span class="crest">T</span> TOUCHLINE <span style="color:#718477;font-weight:500;letter-spacing:.12em">/ STUDIO</span></div><div class="live"><i></i>FRIENDLY · LIVE SIMULATION</div></header><section class="heading"><div><div class="eyebrow">MATCHDAY 01 &nbsp; / &nbsp; PRE-SEASON</div><h1>The game is yours.</h1></div><div class="fixture"><span>RIVERSIDE FC</span><b>VS</b><span>METRO ATHLETIC</span></div></section><section class="match"><div class="scorebar"><div class="team"><span class="badge">RFC</span>RIVERSIDE</div><div class="score"><span id="homeScore">0</span> <span style="color:#637368">:</span> <span id="awayScore">0</span></div><div class="team"><span class="badge away">MA</span>METRO</div><div class="clock" id="clock">00:00</div></div><div class="stadium"><canvas id="pitch" aria-label="Interactive football pitch"></canvas><div class="overlay"><div class="startcard" id="card"><div class="tag">KICK-OFF READY</div><h2>Own the moment.</h2><p>Move with WASD or arrows. Press SPACE to shoot.</p><button class="startbtn" id="start">START MATCH&nbsp; ↗</button></div></div></div></section><div class="footer"><div class="hint"><strong>CONTROLS</strong> &nbsp; WASD / ARROWS · SPACE TO SHOOT</div><div class="controls"><button aria-label="Move up" data-key="ArrowUp">↑</button><button aria-label="Move left" data-key="ArrowLeft">←</button><button aria-label="Move down" data-key="ArrowDown">↓</button><button aria-label="Move right" data-key="ArrowRight">→</button><button class="kick" id="mobileKick">SHOOT</button></div><div class="status" id="status">FULL TIME IS YOURS TO WRITE</div></div></main>
<script>
(()=>{const c=document.querySelector('#pitch'),ctx=c.getContext('2d'),card=document.querySelector('#card'),clock=document.querySelector('#clock'),status=document.querySelector('#status');let w=1000,h=506,started=false,t=0,last=0,score=0;const keys=new Set(),you={x:.28,y:.53},ball={x:.34,y:.53,vx:0,vy:0};function resize(){const r=c.getBoundingClientRect(),d=Math.min(devicePixelRatio||1,2);c.width=Math.round(r.width*d);c.height=Math.round(r.height*d);ctx.setTransform(c.width/w,0,0,c.height/h,0,0)}function line(x1,y1,x2,y2,color='#ffffff99',lw=2){ctx.strokeStyle=color;ctx.lineWidth=lw;ctx.beginPath();ctx.moveTo(x1,y1);ctx.lineTo(x2,y2);ctx.stroke()}function field(){ctx.clearRect(0,0,w,h);for(let i=0;i<10;i++){ctx.fillStyle=i%2?'#347944':'#39834b';ctx.fillRect(0,i*h/10,w,h/10)}ctx.strokeStyle='#ffffffad';ctx.lineWidth=2;ctx.strokeRect(22,18,w-44,h-36);line(w/2,18,w/2,h-18);ctx.beginPath();ctx.arc(w/2,h/2,66,0,7);ctx.stroke();ctx.beginPath();ctx.arc(w/2,h/2,3,0,7);ctx.fillStyle='white';ctx.fill();for(const side of [0,1]){const x=side? w-22:22,dir=side?-1:1;ctx.strokeRect(side?w-145:22,h/2-112,123,224);ctx.strokeRect(side?w-70:22,h/2-57,48,114);ctx.beginPath();ctx.arc(side?w-145:145,h/2,2,0,7);ctx.stroke()}ctx.fillStyle='#fff';for(let i=0;i<16;i++){ctx.globalAlpha=.13+(i%3)*.035;ctx.beginPath();ctx.arc((i*83+27)%w,22+(i%4)*4,1.5,0,7);ctx.fill()}ctx.globalAlpha=1}
function player(x,y,color,n,scale=1){ctx.fillStyle='#06110bb0';ctx.beginPath();ctx.ellipse(x,y+12*scale,10*scale,4*scale,0,0,7);ctx.fill();ctx.fillStyle=color;ctx.beginPath();ctx.arc(x,y,9*scale,0,7);ctx.fill();ctx.strokeStyle='#ffffffc9';ctx.lineWidth=1.5;ctx.stroke();ctx.fillStyle='#fff';ctx.font=`bold ${8*scale}px sans-serif`;ctx.textAlign='center';ctx.textBaseline='middle';ctx.fillText(n,x,y+.5)}function draw(){field();const teammates=[[.12,.28],[.15,.5],[.12,.73],[.23,.33],[.22,.7],[.39,.25],[.41,.48],[.4,.74],[.51,.35],[.52,.68]],opponents=[[.83,.3],[.85,.5],[.83,.7],[.73,.27],[.73,.53],[.73,.76],[.62,.36],[.62,.66],[.57,.48],[.91,.52]];teammates.forEach((p,i)=>player(p[0]*w,p[1]*h,'#e6edda',i+2,.85));opponents.forEach((p,i)=>player(p[0]*w,p[1]*h,'#303aab',i+1,.82));player(you.x*w,you.y*h,'#c7f36a','10',1.14);ctx.fillStyle='#f7f5df';ctx.beginPath();ctx.arc(ball.x*w,ball.y*h,7,0,7);ctx.fill();ctx.strokeStyle='#28332a';ctx.lineWidth=1;ctx.stroke();ctx.beginPath();ctx.arc(ball.x*w-1,ball.y*h-1,2,0,7);ctx.fillStyle='#263128';ctx.fill()}
function kick(){if(!started)return;const dx=1-you.x,dy=.5-you.y,len=Math.hypot(dx,dy)||1;ball.x=you.x+.024;ball.y=you.y;ball.vx=dx/len*.012;ball.vy=dy/len*.012;status.textContent='SHOT! FIND THE TOP CORNER';setTimeout(()=>{if(ball.x>.96){score++;document.querySelector('#homeScore').textContent=score;status.textContent='GOAL! WHAT A FINISH';ball.x=.34;ball.y=.53;ball.vx=ball.vy=0}else status.textContent='KEEP THE PRESSURE ON'},700)}function frame(now){if(started){const dt=Math.min((now-last)/16.67,2);last=now;t+=dt;const speed=.0035*dt;if(keys.has('ArrowUp')||keys.has('w'))you.y-=speed;if(keys.has('ArrowDown')||keys.has('s'))you.y+=speed;if(keys.has('ArrowLeft')||keys.has('a'))you.x-=speed;if(keys.has('ArrowRight')||keys.has('d'))you.x+=speed;you.x=Math.max(.055,Math.min(.92,you.x));you.y=Math.max(.08,Math.min(.92,you.y));ball.x+=ball.vx*dt;ball.y+=ball.vy*dt;ball.vx*=.985;ball.vy*=.985;clock.textContent=String(Math.floor(t/60)).padStart(2,'0')+':'+String(Math.floor(t%60)).padStart(2,'0')}draw();requestAnimationFrame(frame)}document.querySelector('#start').addEventListener('click',()=>{started=true;last=performance.now();card.classList.add('hidden');status.textContent='MATCH IN PROGRESS';requestAnimationFrame(frame)});window.addEventListener('keydown',e=>{if(['ArrowUp','ArrowDown','ArrowLeft','ArrowRight',' '].includes(e.key))e.preventDefault();keys.add(e.key===' '?' ':e.key);if(e.code==='Space')kick()});window.addEventListener('keyup',e=>keys.delete(e.key));document.querySelector('#mobileKick').addEventListener('click',kick);document.querySelectorAll('[data-key]').forEach(b=>{const key=b.dataset.key;b.addEventListener('pointerdown',e=>{e.preventDefault();keys.add(key)});for(const ev of ['pointerup','pointercancel','pointerleave'])b.addEventListener(ev,()=>keys.delete(key))});new ResizeObserver(resize).observe(c);resize();draw()})();
</script></body></html>
HTML
fi

STATIC_DIR="$(cd "$STATIC_DIR" && pwd)"
[[ "$STATIC_DIR" == "$PROJECT_DIR" || "$STATIC_DIR" == "$PROJECT_DIR"/* ]] || { echo 'Static build output must remain inside PROJECT_DIR.' >&2; exit 1; }
[[ -f "$STATIC_DIR/index.html" ]] || { echo "Missing $STATIC_DIR/index.html" >&2; exit 1; }
export PROJECT_DIR STATIC_DIR OPENCODE_WEB_DIR="${OPENCODE_WEB_DIR:?OPENCODE_WEB_DIR is required}"
run mkdir -p "$OPENCODE_WEB_DIR"
run node -e 'const fs=require("node:fs"),path=require("node:path");const project=path.resolve(process.env.PROJECT_DIR),directory=path.resolve(process.env.STATIC_DIR);fs.writeFileSync(path.join(process.env.OPENCODE_WEB_DIR,"deployment-output.json"),JSON.stringify({project,directory}))'

# Keep the server in the foreground so the controller can monitor its lifecycle.
run node -e '
const fs=require("node:fs"),path=require("node:path"),http=require("node:http");
const root=path.resolve(process.env.STATIC_DIR),port=Number(process.env.PORT),mime={".html":"text/html; charset=utf-8",".css":"text/css; charset=utf-8",".js":"text/javascript; charset=utf-8",".json":"application/json; charset=utf-8",".svg":"image/svg+xml",".png":"image/png",".jpg":"image/jpeg",".webp":"image/webp"};
http.createServer((req,res)=>{try{const pathname=decodeURIComponent(new URL(req.url,"http://localhost").pathname),candidate=path.resolve(root,"."+pathname);if(candidate!==root&&!candidate.startsWith(root+path.sep)){res.writeHead(403).end("Forbidden");return}const file=fs.statSync(candidate).isDirectory()?path.join(candidate,"index.html"):candidate;res.setHeader("Content-Type",mime[path.extname(file)]||"application/octet-stream");res.setHeader("Cache-Control","no-store");fs.createReadStream(file).on("error",()=>{if(!res.headersSent)res.writeHead(404);res.end("Not found")}).pipe(res)}catch{res.writeHead(404).end("Not found")}}).listen(port,"0.0.0.0",()=>console.log(`Serving ${root} on port ${port}`));
'