// 이력서 화면 렌더링 + 챗봇 클라이언트
// - data/resume_kor.json : jonghoon-profile 플러그인 resume-pdf 스킬과 같은 스키마
// - config.json          : 배포 워크플로가 생성 (chatApiUrl, turnstileSiteKey)

const $ = (sel) => document.querySelector(sel);

function esc(text) {
  const div = document.createElement("div");
  div.textContent = text == null ? "" : String(text);
  return div.innerHTML;
}

function bullets(items) {
  if (!items || !items.length) return "";
  const lis = items.map((it) => {
    if (typeof it === "string") return `<li>${esc(it)}</li>`;
    const label = it.label ? `<b>${esc(it.label)}</b>${it.text ? ": " : ""}` : "";
    return `<li>${label}${esc(it.text || "")}${bullets(it.items)}</li>`;
  });
  return `<ul>${lis.join("")}</ul>`;
}

function entry(e) {
  const org = e.org ? `<span class="org">${esc(e.org)}</span>` : "";
  return `<div class="entry"><div class="row"><div><span class="title">${esc(e.title)}</span>${org}</div>
    <div class="date">${esc(e.date || "")}</div></div>${bullets(e.bullets)}</div>`;
}

function section(sec) {
  const [first, ...rest] = sec.title.split(" ");
  const tail = rest.length ? ` ${rest.join(" ")}` : "";
  const head = `<h2><span class="accent">${esc(first)}</span>${esc(tail)}</h2>`;
  switch (sec.type) {
    case "groups":
      return head + sec.groups.map((g) => `<h3>${esc(g.title)}</h3>${g.entries.map(entry).join("")}`).join("");
    case "skills":
      return head + `<table class="skills">${sec.skills
        .map((s) => `<tr><td class="cat">${esc(s.category)}</td><td>${esc(s.text || "")}${bullets(s.items)}</td></tr>`)
        .join("")}</table>`;
    case "bullets":
      return head + bullets(sec.items);
    default:
      return head + (sec.entries || []).map(entry).join("");
  }
}

function renderResume(data) {
  const p = data.person;
  // name_html 은 저장소에서 관리하는 신뢰된 값이며 <b> 강조만 쓴다.
  const name = p.name_html || esc(p.name);
  const contacts = (p.contacts || []).map((c) => `<span>${esc(c)}</span>`).join("");
  $("#resume").innerHTML = `<header><h1>${name}</h1><div class="position">${esc(p.position || "")}</div>
    <div class="contacts">${contacts}</div></header>${data.sections.map(section).join("")}`;
}

// ---- Chat ----
// 이름·이메일·동의로 세션을 받은 뒤에만 질문할 수 있다. 대화 기록은 서버(D1)에 저장된다.
const SESSION_KEY = "resumeChatSession";
let config = {};
let turnstileId = null;
let pendingToken = null;

function apiUrl(path) {
  return `${config.chatApiUrl.replace(/\/$/, "")}${path}`;
}

function getSession() {
  try {
    return sessionStorage.getItem(SESSION_KEY);
  } catch {
    return null;
  }
}

function setSession(id) {
  try {
    if (id) sessionStorage.setItem(SESSION_KEY, id);
    else sessionStorage.removeItem(SESSION_KEY);
  } catch {
    /* 저장할 수 없으면 이번 페이지에서만 쓴다. */
  }
  memorySession = id;
}
let memorySession = null;

function currentSession() {
  return memorySession || getSession();
}

function showChat(started) {
  $("#chat-gate").hidden = started;
  $("#chat-body").hidden = !started;
  (started ? $("#chat-input") : $("#gate-name")).focus();
}

function addMsg(kind, text) {
  const div = document.createElement("div");
  div.className = `msg ${kind}`;
  div.textContent = text;
  $("#chat-log").appendChild(div);
  $("#chat-log").scrollTop = $("#chat-log").scrollHeight;
  return div;
}

// Turnstile 토큰은 1회용이므로 세션을 만들 때마다 새로 받는다.
function getTurnstileToken() {
  if (!config.turnstileSiteKey || !window.turnstile) return Promise.resolve("");
  return new Promise((resolve, reject) => {
    pendingToken = { resolve, reject };
    if (turnstileId === null) {
      turnstileId = window.turnstile.render("#turnstile", {
        sitekey: config.turnstileSiteKey,
        execution: "execute",
        appearance: "interaction-only",
        callback: (token) => pendingToken && pendingToken.resolve(token),
        "error-callback": () => pendingToken && pendingToken.reject(new Error("Bot check failed. Please refresh and try again.")),
      });
    } else {
      window.turnstile.reset(turnstileId);
    }
    window.turnstile.execute(turnstileId);
  });
}

async function postJson(path, body) {
  const res = await fetch(apiUrl(path), {
    method: "POST",
    headers: { "Content-Type": "application/json" },
    body: JSON.stringify(body),
  });
  const data = await res.json().catch(() => ({}));
  if (!res.ok) {
    const err = new Error(data.error || "Something went wrong.");
    err.code = data.code;
    throw err;
  }
  return data;
}

async function startSession(e) {
  e.preventDefault();
  const button = $("#chat-gate button[type=submit]");
  if (!config.chatApiUrl) {
    alert("The chatbot is not configured yet.");
    return;
  }
  button.disabled = true;
  try {
    const token = await getTurnstileToken();
    const data = await postJson("/session", {
      name: $("#gate-name").value.trim(),
      email: $("#gate-email").value.trim(),
      consent: $("#gate-consent").checked,
      turnstileToken: token,
    });
    setSession(data.sessionId);
    showChat(true);
  } catch (err) {
    alert(err.message);
  } finally {
    button.disabled = false;
  }
}

async function send(question) {
  const input = $("#chat-input");
  const submit = $("#chat-form button");
  $("#chat-suggest").hidden = true; // 첫 질문 후에는 대화 공간을 넓힌다.
  addMsg("user", question);
  input.value = "";
  submit.disabled = true;
  const pending = addMsg("bot", "…");
  try {
    const data = await postJson("/chat", { sessionId: currentSession(), message: question });
    // 답변의 **굵게**만 표시하고 나머지는 이스케이프한 일반 텍스트로 둔다(줄바꿈·목록은 CSS pre-wrap).
    pending.innerHTML = esc(data.reply).replace(/\*\*(.+?)\*\*/g, "<b>$1</b>");
  } catch (err) {
    pending.remove();
    addMsg("error", err.message);
    if (err.code === "session") {
      setSession(null);
      showChat(false);
    }
  } finally {
    submit.disabled = false;
    input.focus();
  }
}

function setupChat() {
  const panel = $("#chat");
  const toggle = $("#chat-toggle");
  const open = (v) => {
    panel.hidden = !v;
    toggle.setAttribute("aria-expanded", String(v));
    if (v) showChat(Boolean(currentSession()));
  };
  toggle.addEventListener("click", () => open(panel.hidden));
  $("#chat-close").addEventListener("click", () => open(false));
  $("#chat-gate").addEventListener("submit", startSession);
  $("#chat-form").addEventListener("submit", (e) => {
    e.preventDefault();
    const q = $("#chat-input").value.trim();
    if (q) send(q);
  });
  $("#chat-suggest").addEventListener("click", (e) => {
    if (e.target.tagName === "BUTTON") send(e.target.textContent);
  });
}

async function main() {
  setupChat();
  try {
    config = await (await fetch("config.json", { cache: "no-store" })).json();
  } catch {
    config = {};
  }
  try {
    const data = await (await fetch("data/resume_kor.json", { cache: "no-cache" })).json();
    renderResume(data);
  } catch {
    $("#resume").innerHTML = '<p class="loading">Could not load the resume. Please download the PDF.</p>';
  }
}

main();
