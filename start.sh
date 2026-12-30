#!/usr/bin/env bash
set -Eeuo pipefail

PROJECT_DIR="${PROJECT_DIR:-$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)}"
PROJECT_DIR="$(/usr/bin/time -p realpath "$PROJECT_DIR")"
cd "$PROJECT_DIR"
PORT="${PORT:-${APP_PORT:-3000}}"
OPENCODE_WEB_DIR="${OPENCODE_WEB_DIR:-${RUNNER_TEMP:-/tmp}/omgithub-web}"
export PORT

[[ "$PORT" =~ ^[0-9]+$ ]] && (( PORT > 0 && PORT < 65536 )) || { echo 'PORT must be between 1 and 65535.' >&2; exit 1; }
/usr/bin/time -p mkdir -p "$OPENCODE_WEB_DIR"

if [[ -f package.json ]]; then
  if [[ -f package-lock.json ]]; then
    /usr/bin/time -p npm ci --no-audit --no-fund
  else
    /usr/bin/time -p npm install --no-audit --no-fund
  fi
  /usr/bin/time -p npm run build --if-present
fi

static_dir=''
for candidate in dist build out public .; do
  if [[ -f "$candidate/index.html" ]]; then
    static_dir="$(/usr/bin/time -p realpath "$candidate")"
    break
  fi
done
if [[ -z "$static_dir" && ! -f package.json ]]; then
  # This repository has no authored app yet; bootstrap the requested playable demo
  # as a generated static build artifact, keeping it inside PROJECT_DIR.
  /usr/bin/time -p mkdir -p "$PROJECT_DIR/dist"
  /usr/bin/time -p /usr/bin/tee "$PROJECT_DIR/dist/index.html" >/dev/null <<'HTML'
<!doctype html>
<html lang="en">
<head>
<meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1,viewport-fit=cover"><meta name="theme-color" content="#11151f">
<title>Slice Club — Fruit Frenzy</title>
<style>
:root{color-scheme:dark;--ink:#f4f3ef;--muted:#a6adba;--lime:#d9ff59;--pink:#ff668b;--panel:#1a202c;--line:#303948}*{box-sizing:border-box}body{margin:0;min-height:100vh;background:radial-gradient(ellipse at 12% 3%,#243044 0,transparent 34%),radial-gradient(ellipse at 92% 90%,#29213b 0,transparent 40%),#11151f;color:var(--ink);font:500 15px/1.4 Inter,ui-sans-serif,system-ui,-apple-system,"Segoe UI",sans-serif;display:flex;justify-content:center}button{font:inherit;color:inherit}.shell{width:min(1160px,100%);padding:26px 34px 30px;display:flex;flex-direction:column;gap:22px}.top{display:flex;justify-content:space-between;align-items:center}.brand{display:flex;align-items:center;gap:11px;font-weight:850;letter-spacing:.09em;font-size:14px}.brand-mark{width:35px;height:35px;border-radius:12px;background:var(--lime);color:#151b20;display:grid;place-items:center;font-size:20px;transform:rotate(-9deg)}.status{color:#b9c0c9;font-size:12px;letter-spacing:.13em;text-transform:uppercase}.status i{display:inline-block;width:7px;height:7px;border-radius:50%;background:var(--lime);margin-right:8px;box-shadow:0 0 12px var(--lime)}main{display:grid;grid-template-columns:minmax(245px,.78fr) minmax(0,1.65fr);gap:26px;flex:1;min-height:0}.intro{padding:26px 2px;display:flex;flex-direction:column;align-items:flex-start}.eyebrow{color:var(--lime);letter-spacing:.2em;text-transform:uppercase;font-size:11px;font-weight:800}.intro h1{font-size:clamp(42px,5vw,68px);line-height:.98;letter-spacing:-.065em;margin:18px 0 15px;max-width:400px}.intro h1 span{color:var(--lime)}.intro p{color:var(--muted);line-height:1.7;max-width:330px;margin:0}.stats{display:grid;grid-template-columns:1fr 1fr;gap:10px;width:100%;margin-top:30px}.stat{background:rgba(26,32,44,.8);border:1px solid var(--line);border-radius:16px;padding:13px 15px}.stat small{display:block;color:var(--muted);text-transform:uppercase;letter-spacing:.13em;font-size:10px;font-weight:750}.stat strong{display:block;font-size:28px;letter-spacing:-.05em;margin-top:3px}.tips{margin-top:auto;padding-top:24px;color:#8e97a5;font-size:12px}.key{display:inline-grid;place-items:center;border:1px solid #4a5361;border-radius:6px;padding:2px 7px;color:#e8e8e4;margin:0 3px}.board{background:linear-gradient(145deg,#202837,#171d29 60%);border:1px solid #3a4556;border-radius:25px;box-shadow:0 26px 70px #0005,inset 0 1px #ffffff0c;min-height:520px;position:relative;overflow:hidden;touch-action:none}.board:before{content:"";position:absolute;inset:0;background:radial-gradient(ellipse at 50% 100%,#d9ff5910,transparent 55%),linear-gradient(transparent 96%,#ffffff08 97%);background-size:auto,100% 42px;pointer-events:none}.board-head{position:absolute;z-index:2;top:17px;left:20px;right:20px;display:flex;justify-content:space-between;align-items:center;pointer-events:none}.round{font-size:11px;color:#aeb7c4;text-transform:uppercase;letter-spacing:.15em}.lives{color:var(--pink);letter-spacing:5px;font-size:15px}.canvas{position:absolute;inset:0;width:100%;height:100%;touch-action:none}.overlay{position:absolute;inset:0;z-index:3;display:grid;place-items:center;background:linear-gradient(0deg,#11151f80,#11151f35);transition:opacity .25s}.overlay.hidden{opacity:0;pointer-events:none}.welcome{text-align:center;padding:24px}.welcome .fruit{font-size:48px;filter:drop-shadow(0 10px 18px #0008)}.welcome h2{font-size:29px;letter-spacing:-.04em;margin:8px 0}.welcome p{color:#b5bdc8;margin:0 0 19px;font-size:13px}.start{border:0;background:var(--lime);color:#172018;font-weight:850;border-radius:999px;padding:13px 24px;cursor:pointer;box-shadow:0 7px 26px #d9ff5933;transition:transform .15s,filter .15s}.start:hover{transform:translateY(-2px);filter:brightness(1.05)}.combo{position:absolute;z-index:2;left:50%;top:37%;transform:translate(-50%,-50%) scale(.8);font-size:clamp(24px,4vw,42px);font-weight:950;font-style:italic;letter-spacing:-.05em;color:var(--lime);text-shadow:0 5px 22px #000;opacity:0;pointer-events:none;transition:all .16s}.combo.pop{opacity:1;transform:translate(-50%,-50%) scale(1)}.bottom-note{display:flex;justify-content:space-between;color:#778291;font-size:11px;letter-spacing:.06em}.bottom-note b{color:#b2bbc7;font-weight:600}@media(max-width:760px){.shell{padding:17px 16px calc(15px + env(safe-area-inset-bottom));gap:13px}.top{min-height:36px}.status{font-size:10px}.brand{font-size:12px}.brand-mark{width:31px;height:31px}main{display:flex;flex-direction:column-reverse;gap:12px}.board{min-height:clamp(320px,52vh,450px);flex:1}.intro{padding:8px 3px 0;display:grid;grid-template-columns:1fr auto;align-items:center;column-gap:12px}.eyebrow{font-size:9px;grid-column:1/-1}.intro h1{font-size:33px;margin:6px 0 3px}.intro p,.tips{display:none}.stats{width:auto;margin:0;gap:6px}.stat{padding:7px 10px;border-radius:12px;min-width:70px}.stat small{font-size:8px}.stat strong{font-size:20px}.bottom-note{font-size:9px}.welcome .fruit{font-size:40px}}@media(max-height:700px) and (min-width:761px){.shell{padding-top:15px;padding-bottom:15px;gap:12px}.board{min-height:420px}.intro{padding:10px 2px}}
</style>
</head>
<body>
<div class="shell"><header class="top"><div class="brand"><span class="brand-mark">✦</span> SLICE CLUB</div><div class="status"><i></i>ARCADE OPEN</div></header>
<main><section class="intro"><div class="eyebrow">Fruit frenzy · endless mode</div><h1>Slice into<br>the <span>streak.</span></h1><p>One blade. A sky full of fruit. Chain clean cuts to charge your combo and chase a new high score.</p><div class="stats"><div class="stat"><small>Score</small><strong id="score">0000</strong></div><div class="stat"><small>Best</small><strong id="best">0000</strong></div></div><div class="tips">Swipe or drag to slice <span class="key">SPACE</span> to start</div></section>
<section class="board" aria-label="Fruit slicing game"><div class="board-head"><span class="round" id="round">READY WHEN YOU ARE</span><span class="lives" id="lives">♥ ♥ ♥</span></div><canvas class="canvas" id="game" aria-label="Game playfield"></canvas><div class="combo" id="combo">3× COMBO!</div><div class="overlay" id="overlay"><div class="welcome"><div class="fruit">🍉 🍊 🍋</div><h2>Ready, blade?</h2><p>Swipe through fruit. Dodge the bombs.</p><button class="start" id="start">Start game</button></div></div></section></main>
<footer class="bottom-note"><span><b>TIP:</b> Keep your blade moving for combo chains</span><span>NO ADS · JUST FRUIT</span></footer></div>
<script>
(()=>{const canvas=document.querySelector('#game'),ctx=canvas.getContext('2d'),board=canvas.parentElement,overlay=document.querySelector('#overlay'),scoreEl=document.querySelector('#score'),bestEl=document.querySelector('#best'),livesEl=document.querySelector('#lives'),roundEl=document.querySelector('#round'),comboEl=document.querySelector('#combo');let w=0,h=0,dpr=1,playing=false,score=0,lives=3,lastSpawn=0,lastTime=0,lastCut=0,chain=0,items=[],sparks=[],trail=[],pointer=null,best=Number(localStorage.getItem('sliceClubBest')||0);bestEl.textContent=String(best).padStart(4,'0');const fruitTypes=[['#ff607d','#bd234d','🍉'],['#ffad48','#ed642d','🍊'],['#ffe45b','#eca821','🍋'],['#b9ef66','#55ac50','🥝'],['#ca83ff','#7642cb','🍇'],['#ff7eab','#d94172','🍑']];function resize(){const r=board.getBoundingClientRect();dpr=Math.min(devicePixelRatio||1,2);w=r.width;h=r.height;canvas.width=w*dpr;canvas.height=h*dpr;ctx.setTransform(dpr,0,0,dpr,0,0)}new ResizeObserver(resize).observe(board);resize();function start(){score=0;lives=3;chain=0;items=[];sparks=[];trail=[];lastSpawn=performance.now();lastTime=lastSpawn;playing=true;overlay.classList.add('hidden');roundEl.textContent='ENDLESS RUN';updateHud()}document.querySelector('#start').addEventListener('click',start);addEventListener('keydown',e=>{if(e.code==='Space'){e.preventDefault();if(!playing)start()}});function updateHud(){scoreEl.textContent=String(score).padStart(4,'0');livesEl.textContent=Array.from({length:3},(_,i)=>i<lives?'♥':'♡').join(' ')}function spawn(){const count=1+Math.floor(Math.random()*2);for(let n=0;n<count;n++){const bomb=Math.random()<.11,type=fruitTypes[Math.floor(Math.random()*fruitTypes.length)];items.push({x:w*(.24+Math.random()*.52),y:h+25,vx:(Math.random()-.5)*3.2,vy:-10-Math.random()*3.4,r:22+Math.random()*8,bomb,colors:type,cut:false,spin:Math.random()*6})}}function point(e){const r=canvas.getBoundingClientRect();return{x:e.clientX-r.left,y:e.clientY-r.top}}canvas.addEventListener('pointerdown',e=>{canvas.setPointerCapture(e.pointerId);pointer=point(e);trail=[{...pointer,t:performance.now()}]});canvas.addEventListener('pointermove',e=>{if(!pointer||!playing)return;const p=point(e),now=performance.now();trail.push({...p,t:now});if(trail.length>12)trail.shift();for(const item of items){if(item.cut)continue;const dx=p.x-pointer.x,dy=p.y-pointer.y,px=pointer.x-item.x,py=pointer.y-item.y,l=dx*dx+dy*dy,t=l?Math.max(0,Math.min(1,-(px*dx+py*dy)/l)):0,dist=Math.hypot(px+t*dx,py+t*dy);if(dist<item.r+6){if(item.bomb){endGame();break}item.cut=true;const now=performance.now();chain=now-lastCut<950?chain+1:1;lastCut=now;score+=10*Math.min(chain,5);updateHud();if(chain>=2){comboEl.textContent=chain+'× COMBO!';comboEl.classList.add('pop');clearTimeout(comboEl.timer);comboEl.timer=setTimeout(()=>comboEl.classList.remove('pop'),520)}burst(item.x,item.y,item.colors[0])}}pointer=p});for(const name of ['pointerup','pointercancel','lostpointercapture'])canvas.addEventListener(name,()=>pointer=null);function burst(x,y,color){for(let i=0;i<12;i++){const a=Math.random()*Math.PI*2,s=1+Math.random()*4;sparks.push({x,y,vx:Math.cos(a)*s,vy:Math.sin(a)*s,r:2+Math.random()*3,color,life:1})}}function endGame(){playing=false;roundEl.textContent='RUN COMPLETE';if(score>best){best=score;localStorage.setItem('sliceClubBest',best);bestEl.textContent=String(best).padStart(4,'0')}overlay.querySelector('h2').textContent='Nice slicing!';overlay.querySelector('p').textContent='You scored '+score+' points. One more run?';document.querySelector('#start').textContent='Play again';overlay.classList.remove('hidden')}function drawFruit(o){ctx.save();ctx.translate(o.x,o.y);o.spin+=.025;ctx.rotate(Math.sin(o.spin)*.18);if(o.bomb){ctx.fillStyle='#181b22';ctx.beginPath();ctx.arc(0,0,o.r,0,Math.PI*2);ctx.fill();ctx.strokeStyle='#f8bd56';ctx.lineWidth=4;ctx.beginPath();ctx.moveTo(o.r*.4,-o.r*.7);ctx.quadraticCurveTo(o.r*.95,-o.r*1.5,o.r*1.2,-o.r*.9);ctx.stroke();ctx.fillStyle='#fff';ctx.font='bold '+o.r+'px system-ui';ctx.textAlign='center';ctx.textBaseline='middle';ctx.fillText('✦',0,1)}else{const g=ctx.createRadialGradient(-o.r*.35,-o.r*.4,2,0,0,o.r*1.2);g.addColorStop(0,'#fff9');g.addColorStop(.24,o.colors[0]);g.addColorStop(1,o.colors[1]);ctx.fillStyle=g;ctx.beginPath();ctx.arc(0,0,o.r,0,Math.PI*2);ctx.fill();ctx.fillStyle='#fff8';ctx.beginPath();ctx.ellipse(-o.r*.25,-o.r*.35,o.r*.17,o.r*.09,-.7,0,Math.PI*2);ctx.fill();ctx.strokeStyle='#a9db71';ctx.lineWidth=3;ctx.beginPath();ctx.moveTo(0,-o.r+2);ctx.quadraticCurveTo(5,-o.r-8,10,-o.r-6);ctx.stroke()}ctx.restore()}function frame(now){const dt=Math.min((now-lastTime)/16.67,2);lastTime=now;ctx.clearRect(0,0,w,h);ctx.save();ctx.strokeStyle='#ffffff08';ctx.lineWidth=1;for(let y=60;y<h;y+=42){ctx.beginPath();ctx.moveTo(0,y);ctx.lineTo(w,y);ctx.stroke()}ctx.restore();if(playing){if(now-lastSpawn>720){spawn();lastSpawn=now}for(const o of items){o.x+=o.vx*dt;o.y+=o.vy*dt;o.vy+=.19*dt;if(!o.cut)drawFruit(o);if(o.y>h+o.r&&!o.cut&&!o.bomb){lives--;o.cut=true;updateHud();if(lives<=0)endGame()}}items=items.filter(o=>o.y<h+80);for(const s of sparks){s.x+=s.vx*dt;s.y+=s.vy*dt;s.vy+=.12*dt;s.life-=.025*dt;ctx.globalAlpha=Math.max(0,s.life);ctx.fillStyle=s.color;ctx.beginPath();ctx.arc(s.x,s.y,s.r,0,Math.PI*2);ctx.fill()}ctx.globalAlpha=1;sparks=sparks.filter(s=>s.life>0)}else{const t=now*.001;fruitTypes.slice(0,4).forEach((f,i)=>{const x=w*(.25+i*.17),y=h*.55+Math.sin(t*1.4+i)*18;drawFruit({x,y,r:23,colors:f,spin:t+i,bomb:false})})}const time=performance.now();trail=trail.filter(p=>time-p.t<180);if(trail.length>1){ctx.lineCap='round';for(let i=1;i<trail.length;i++){ctx.beginPath();ctx.moveTo(trail[i-1].x,trail[i-1].y);ctx.lineTo(trail[i].x,trail[i].y);ctx.strokeStyle='rgba(217,255,89,'+(i/trail.length*.85)+')';ctx.lineWidth=2+i/trail.length*7;ctx.shadowColor='#d9ff59';ctx.shadowBlur=14;ctx.stroke()}ctx.shadowBlur=0}requestAnimationFrame(frame)}requestAnimationFrame(frame)})();
</script></body></html>
HTML
  static_dir="$(/usr/bin/time -p realpath "$PROJECT_DIR/dist")"
fi
if [[ -z "$static_dir" ]]; then
  echo "No built static site found. Add a root index.html or build output in dist/, build/, out/, or public/." >&2
  exit 1
fi
case "$static_dir/" in
  "$PROJECT_DIR/"*) ;;
  *) echo 'Static output must be inside PROJECT_DIR.' >&2; exit 1 ;;
esac

/usr/bin/time -p node --input-type=module -e '
import { mkdirSync, writeFileSync } from "node:fs";
const [metadataDir, project, directory] = process.argv.slice(1);
mkdirSync(metadataDir, { recursive: true });
writeFileSync(`${metadataDir}/deployment-output.json`, JSON.stringify({ project, directory }));
' "$OPENCODE_WEB_DIR" "$PROJECT_DIR" "$static_dir"

# Serve the built static directory in the foreground; the controller owns this process.
/usr/bin/time -p node --input-type=module -e '
import { createServer } from "node:http";
import { readFileSync, statSync } from "node:fs";
import { extname, join, resolve } from "node:path";
const root = resolve(process.argv[1]);
const mime = { ".html":"text/html; charset=utf-8", ".css":"text/css; charset=utf-8", ".js":"text/javascript; charset=utf-8", ".mjs":"text/javascript; charset=utf-8", ".json":"application/json", ".svg":"image/svg+xml", ".png":"image/png", ".jpg":"image/jpeg", ".jpeg":"image/jpeg", ".webp":"image/webp", ".ico":"image/x-icon", ".woff2":"font/woff2" };
createServer((req, res) => {
  try {
    const pathname = decodeURIComponent(new URL(req.url, "http://localhost").pathname);
    let file = resolve(root, `.${pathname}`);
    if (file !== root && !file.startsWith(`${root}/`)) { res.writeHead(403); res.end("Forbidden"); return; }
    if (statSync(file).isDirectory()) file = join(file, "index.html");
    let body;
    try { body = readFileSync(file); }
    catch (error) {
      if (error.code !== "ENOENT") throw error;
      file = join(root, "index.html");
      body = readFileSync(file);
    }
    res.writeHead(200, { "Content-Type": mime[extname(file)] || "application/octet-stream", "Cache-Control": "no-cache" });
    res.end(body);
  } catch (error) { res.writeHead(error.code === "ENOENT" ? 404 : 500); res.end(error.code === "ENOENT" ? "Not found" : "Server error"); }
}).listen(Number(process.env.PORT || 3000), "0.0.0.0", () => console.log(`Serving ${root} on port ${process.env.PORT || 3000}`));
' "$static_dir"
