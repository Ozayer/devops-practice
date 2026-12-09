<!DOCTYPE html>
<html lang="en">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>Live on AWS EC2</title>
<style>
  :root {
    --bg: #070b14;
    --card: rgba(255, 255, 255, 0.06);
    --line: rgba(255, 255, 255, 0.12);
    --text: #e8ecf4;
    --muted: #8b95a9;
    --accent: #ff9900;
    --accent2: #4cc9f0;
    --ok: #3ddc97;
  }
  * { box-sizing: border-box; margin: 0; padding: 0; }
  body {
    min-height: 100vh;
    display: grid;
    place-items: center;
    padding: 24px;
    background: var(--bg);
    color: var(--text);
    font-family: ui-sans-serif, system-ui, -apple-system, "Segoe UI", Roboto, sans-serif;
    overflow-x: hidden;
  }

  /* animated glow blobs */
  .blob {
    position: fixed;
    width: 520px; height: 520px;
    border-radius: 50%;
    filter: blur(110px);
    opacity: 0.35;
    z-index: 0;
    animation: drift 18s ease-in-out infinite alternate;
  }
  .blob.a { background: var(--accent); top: -160px; left: -140px; }
  .blob.b { background: var(--accent2); bottom: -180px; right: -120px; animation-delay: -9s; }
  @keyframes drift {
    from { transform: translate(0, 0) scale(1); }
    to   { transform: translate(60px, 40px) scale(1.15); }
  }

  .card {
    position: relative;
    z-index: 1;
    width: min(760px, 100%);
    background: var(--card);
    border: 1px solid var(--line);
    border-radius: 22px;
    padding: 40px;
    backdrop-filter: blur(18px);
    -webkit-backdrop-filter: blur(18px);
    box-shadow: 0 30px 80px rgba(0, 0, 0, 0.45);
    animation: rise 0.8s ease both;
  }
  @keyframes rise {
    from { opacity: 0; transform: translateY(18px); }
    to   { opacity: 1; transform: translateY(0); }
  }

  .status {
    display: inline-flex;
    align-items: center;
    gap: 8px;
    font-size: 13px;
    color: var(--ok);
    background: rgba(61, 220, 151, 0.1);
    border: 1px solid rgba(61, 220, 151, 0.3);
    padding: 6px 12px;
    border-radius: 999px;
  }
  .dot {
    width: 8px; height: 8px;
    border-radius: 50%;
    background: var(--ok);
    box-shadow: 0 0 0 0 rgba(61, 220, 151, 0.6);
    animation: pulse 2s infinite;
  }
  @keyframes pulse {
    70%  { box-shadow: 0 0 0 10px rgba(61, 220, 151, 0); }
    100% { box-shadow: 0 0 0 0 rgba(61, 220, 151, 0); }
  }

  h1 {
    margin: 22px 0 8px;
    font-size: clamp(30px, 6vw, 52px);
    line-height: 1.08;
    letter-spacing: -0.02em;
  }
  h1 span {
    background: linear-gradient(90deg, var(--accent), var(--accent2));
    -webkit-background-clip: text;
    background-clip: text;
    color: transparent;
  }
  .sub { color: var(--muted); font-size: 17px; max-width: 52ch; }

  .grid {
    display: grid;
    grid-template-columns: repeat(auto-fit, minmax(170px, 1fr));
    gap: 12px;
    margin: 30px 0 24px;
  }
  .tile {
    background: rgba(0, 0, 0, 0.25);
    border: 1px solid var(--line);
    border-radius: 14px;
    padding: 14px 16px;
  }
  .tile small {
    display: block;
    color: var(--muted);
    font-size: 11px;
    text-transform: uppercase;
    letter-spacing: 0.08em;
    margin-bottom: 6px;
  }
  .tile b {
    font-family: ui-monospace, SFMono-Regular, Menlo, Consolas, monospace;
    font-size: 15px;
    font-weight: 600;
    word-break: break-all;
  }

  .terminal {
    background: #05080f;
    border: 1px solid var(--line);
    border-radius: 14px;
    overflow: hidden;
  }
  .bar {
    display: flex;
    gap: 7px;
    padding: 10px 14px;
    border-bottom: 1px solid var(--line);
  }
  .bar i { width: 10px; height: 10px; border-radius: 50%; background: #2a3142; }
  .bar i:nth-child(1) { background: #ff5f57; }
  .bar i:nth-child(2) { background: #febc2e; }
  .bar i:nth-child(3) { background: #28c840; }
  pre {
    padding: 16px 18px;
    font-family: ui-monospace, SFMono-Regular, Menlo, Consolas, monospace;
    font-size: 13.5px;
    line-height: 1.7;
    min-height: 150px;
    white-space: pre-wrap;
    color: #b9c3d6;
  }
  pre .p { color: var(--accent); }
  pre .ok { color: var(--ok); }
  .cursor {
    display: inline-block;
    width: 8px; height: 15px;
    background: var(--accent2);
    vertical-align: -2px;
    animation: blink 1s steps(1) infinite;
  }
  @keyframes blink { 50% { opacity: 0; } }

  .chips { display: flex; flex-wrap: wrap; gap: 8px; margin-top: 24px; }
  .chip {
    font-size: 12.5px;
    color: var(--muted);
    border: 1px solid var(--line);
    padding: 6px 12px;
    border-radius: 999px;
    transition: color 0.2s, border-color 0.2s, transform 0.2s;
  }
  .chip:hover { color: var(--text); border-color: var(--accent); transform: translateY(-2px); }

  footer { margin-top: 24px; color: var(--muted); font-size: 12.5px; }

  @media (prefers-reduced-motion: reduce) {
    *, *::before, *::after { animation: none !important; transition: none !important; }
  }
</style>
</head>
<body>
  <div class="blob a"></div>
  <div class="blob b"></div>

  <main class="card">
    <div class="status"><span class="dot"></span> Server online</div>

    <h1>Hello from my <span>EC2 instance</span></h1>
    <p class="sub">This page is served from a virtual server I launched and configured myself on AWS. No more plain "Hello World".</p>

    <section class="grid">
      <div class="tile"><small>Host</small><b id="host">-</b></div>
      <div class="tile"><small>Local time</small><b id="clock">-</b></div>
      <div class="tile"><small>Time on page</small><b id="uptime">0s</b></div>
      <div class="tile"><small>Your browser</small><b id="browser">-</b></div>
    </section>

    <div class="terminal">
      <div class="bar"><i></i><i></i><i></i></div>
      <pre id="term"></pre>
    </div>

    <div class="chips">
      <span class="chip">Amazon EC2</span>
      <span class="chip">VPC</span>
      <span class="chip">Security Groups</span>
      <span class="chip">SSH</span>
      <span class="chip">Amazon Linux</span>
      <span class="chip">t3.micro</span>
    </div>

    <footer>Built and deployed by hand. Part of my DevOps practice.</footer>
  </main>

<script>
  // live info tiles
  document.getElementById('host').textContent = location.host || 'localhost';
  const ua = navigator.userAgent;
  document.getElementById('browser').textContent =
    /Edg\//.test(ua) ? 'Edge' : /Chrome\//.test(ua) ? 'Chrome' :
    /Firefox\//.test(ua) ? 'Firefox' : /Safari\//.test(ua) ? 'Safari' : 'Unknown';

  const start = Date.now();
  function tick() {
    document.getElementById('clock').textContent =
      new Date().toLocaleTimeString([], { hour: '2-digit', minute: '2-digit', second: '2-digit' });
    const s = Math.floor((Date.now() - start) / 1000);
    document.getElementById('uptime').textContent =
      s < 60 ? s + 's' : Math.floor(s / 60) + 'm ' + (s % 60) + 's';
  }
  tick();
  setInterval(tick, 1000);

  // typing terminal
  const lines = [
    ['$ ', 'ssh ec2-user@my-instance', 'p'],
    ['', 'Connection established.', 'ok'],
    ['$ ', 'sudo swapon --show', 'p'],
    ['', '/swapfile  file  2G  active', 'ok'],
    ['$ ', 'systemctl status web', 'p'],
    ['', 'Active: running. Serving this page.', 'ok'],
  ];
  const term = document.getElementById('term');
  const cursor = '<span class="cursor"></span>';
  let li = 0, ci = 0, out = '';

  function render(partial) { term.innerHTML = out + partial + cursor; }

  function step() {
    if (li >= lines.length) { render(''); return; }
    const [prefix, text, cls] = lines[li];
    if (ci === 0 && prefix) out += '<span class="p">' + prefix + '</span>';
    if (ci < text.length) {
      ci++;
      render('<span class="' + (cls === 'ok' ? 'ok' : '') + '">' + text.slice(0, ci) + '</span>');
      setTimeout(step, cls === 'p' ? 55 : 14);
    } else {
      out += '<span class="' + (cls === 'ok' ? 'ok' : '') + '">' + text + '</span>\n';
      li++; ci = 0;
      render('');
      setTimeout(step, 380);
    }
  }
  step();
</script>
</body>
</html>
