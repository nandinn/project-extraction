var st = Object.defineProperty;
var lt = (n, e, t) =>
  e in n
    ? st(n, e, { enumerable: !0, configurable: !0, writable: !0, value: t })
    : (n[e] = t);
var ee = (n, e, t) => lt(n, typeof e != "symbol" ? e + "" : e, t);
(function () {
  const e = document.createElement("link").relList;
  if (e && e.supports && e.supports("modulepreload")) return;
  for (const i of document.querySelectorAll('link[rel="modulepreload"]')) r(i);
  new MutationObserver((i) => {
    for (const s of i)
      if (s.type === "childList")
        for (const o of s.addedNodes)
          o.tagName === "LINK" && o.rel === "modulepreload" && r(o);
  }).observe(document, { childList: !0, subtree: !0 });
  function t(i) {
    const s = {};
    return (
      i.integrity && (s.integrity = i.integrity),
      i.referrerPolicy && (s.referrerPolicy = i.referrerPolicy),
      i.crossOrigin === "use-credentials"
        ? (s.credentials = "include")
        : i.crossOrigin === "anonymous"
        ? (s.credentials = "omit")
        : (s.credentials = "same-origin"),
      s
    );
  }
  function r(i) {
    if (i.ep) return;
    i.ep = !0;
    const s = t(i);
    fetch(i.href, s);
  }
})();
function _() {}
const Je = (n) => n;
function ot(n, e) {
  for (const t in e) n[t] = e[t];
  return n;
}
function Qe(n) {
  return n();
}
function Pe() {
  return Object.create(null);
}
function fe(n) {
  n.forEach(Qe);
}
function Ve(n) {
  return typeof n == "function";
}
function q(n, e) {
  return n != n
    ? e == e
    : n !== e || (n && typeof n == "object") || typeof n == "function";
}
let _e;
function le(n, e) {
  return n === e
    ? !0
    : (_e || (_e = document.createElement("a")), (_e.href = e), n === _e.href);
}
function ct(n) {
  return Object.keys(n).length === 0;
}
function ft(n, ...e) {
  if (n == null) {
    for (const r of e) r(void 0);
    return _;
  }
  const t = n.subscribe(...e);
  return t.unsubscribe ? () => t.unsubscribe() : t;
}
function He(n, e, t) {
  n.$$.on_destroy.push(ft(e, t));
}
function at(n, e, t, r) {
  if (n) {
    const i = We(n, e, t, r);
    return n[0](i);
  }
}
function We(n, e, t, r) {
  return n[1] && r ? ot(t.ctx.slice(), n[1](r(e))) : t.ctx;
}
function ut(n, e, t, r) {
  return n[2], e.dirty;
}
function dt(n, e, t, r, i, s) {
  if (i) {
    const o = We(e, t, r, s);
    n.p(o, i);
  }
}
function mt(n) {
  if (n.ctx.length > 32) {
    const e = [],
      t = n.ctx.length / 32;
    for (let r = 0; r < t; r++) e[r] = -1;
    return e;
  }
  return -1;
}
const Ye = typeof window < "u";
let ht = Ye ? () => window.performance.now() : () => Date.now(),
  Fe = Ye ? (n) => requestAnimationFrame(n) : _;
const oe = new Set();
function et(n) {
  oe.forEach((e) => {
    e.c(n) || (oe.delete(e), e.f());
  }),
    oe.size !== 0 && Fe(et);
}
function pt(n) {
  let e;
  return (
    oe.size === 0 && Fe(et),
    {
      promise: new Promise((t) => {
        oe.add((e = { c: n, f: t }));
      }),
      abort() {
        oe.delete(e);
      },
    }
  );
}
function c(n, e) {
  n.appendChild(e);
}
function tt(n) {
  if (!n) return document;
  const e = n.getRootNode ? n.getRootNode() : n.ownerDocument;
  return e && e.host ? e : n.ownerDocument;
}
function gt(n) {
  const e = m("style");
  return (e.textContent = "/* empty */"), _t(tt(n), e), e.sheet;
}
function _t(n, e) {
  return c(n.head || n, e), e.sheet;
}
function L(n, e, t) {
  n.insertBefore(e, t || null);
}
function x(n) {
  n.parentNode && n.parentNode.removeChild(n);
}
function nt(n, e) {
  for (let t = 0; t < n.length; t += 1) n[t] && n[t].d(e);
}
function m(n) {
  return document.createElement(n);
}
function P(n) {
  return document.createElementNS("http://www.w3.org/2000/svg", n);
}
function $(n) {
  return document.createTextNode(n);
}
function C() {
  return $(" ");
}
function we() {
  return $("");
}
function l(n, e, t) {
  t == null
    ? n.removeAttribute(e)
    : n.getAttribute(e) !== t && n.setAttribute(e, t);
}
function bt(n) {
  return Array.from(n.childNodes);
}
function j(n, e) {
  (e = "" + e), n.data !== e && (n.data = e);
}
function se(n, e, t, r) {
  t == null ? n.style.removeProperty(e) : n.style.setProperty(e, t, "");
}
function Ct(n, e, { bubbles: t = !1, cancelable: r = !1 } = {}) {
  return new CustomEvent(n, { detail: e, bubbles: t, cancelable: r });
}
const Ce = new Map();
let $e = 0;
function $t(n) {
  let e = 5381,
    t = n.length;
  for (; t--; ) e = ((e << 5) - e) ^ n.charCodeAt(t);
  return e >>> 0;
}
function vt(n, e) {
  const t = { stylesheet: gt(e), rules: {} };
  return Ce.set(n, t), t;
}
function Oe(n, e, t, r, i, s, o, f = 0) {
  const u = 16.666 / r;
  let a = `{
`;
  for (let y = 0; y <= 1; y += u) {
    const F = e + (t - e) * s(y);
    a +=
      y * 100 +
      `%{${o(F, 1 - F)}}
`;
  }
  const h =
      a +
      `100% {${o(t, 1 - t)}}
}`,
    d = `__svelte_${$t(h)}_${f}`,
    V = tt(n),
    { stylesheet: v, rules: g } = Ce.get(V) || vt(V, n);
  g[d] ||
    ((g[d] = !0), v.insertRule(`@keyframes ${d} ${h}`, v.cssRules.length));
  const b = n.style.animation || "";
  return (
    (n.style.animation = `${
      b ? `${b}, ` : ""
    }${d} ${r}ms linear ${i}ms 1 both`),
    ($e += 1),
    d
  );
}
function wt(n, e) {
  const t = (n.style.animation || "").split(", "),
    r = t.filter(
      e ? (s) => s.indexOf(e) < 0 : (s) => s.indexOf("__svelte") === -1
    ),
    i = t.length - r.length;
  i && ((n.style.animation = r.join(", ")), ($e -= i), $e || xt());
}
function xt() {
  Fe(() => {
    $e ||
      (Ce.forEach((n) => {
        const { ownerNode: e } = n.stylesheet;
        e && x(e);
      }),
      Ce.clear());
  });
}
let me;
function de(n) {
  me = n;
}
function yt() {
  if (!me) throw new Error("Function called outside component initialization");
  return me;
}
function kt(n) {
  yt().$$.on_destroy.push(n);
}
const ie = [],
  Se = [];
let ce = [];
const Be = [],
  Lt = Promise.resolve();
let ke = !1;
function Vt() {
  ke || ((ke = !0), Lt.then(rt));
}
function he(n) {
  ce.push(n);
}
const xe = new Set();
let ne = 0;
function rt() {
  if (ne !== 0) return;
  const n = me;
  do {
    try {
      for (; ne < ie.length; ) {
        const e = ie[ne];
        ne++, de(e), Ht(e.$$);
      }
    } catch (e) {
      throw ((ie.length = 0), (ne = 0), e);
    }
    for (de(null), ie.length = 0, ne = 0; Se.length; ) Se.pop()();
    for (let e = 0; e < ce.length; e += 1) {
      const t = ce[e];
      xe.has(t) || (xe.add(t), t());
    }
    ce.length = 0;
  } while (ie.length);
  for (; Be.length; ) Be.pop()();
  (ke = !1), xe.clear(), de(n);
}
function Ht(n) {
  if (n.fragment !== null) {
    n.update(), fe(n.before_update);
    const e = n.dirty;
    (n.dirty = [-1]),
      n.fragment && n.fragment.p(n.ctx, e),
      n.after_update.forEach(he);
  }
}
function Ft(n) {
  const e = [],
    t = [];
  ce.forEach((r) => (n.indexOf(r) === -1 ? e.push(r) : t.push(r))),
    t.forEach((r) => r()),
    (ce = e);
}
let ue;
function Mt() {
  return (
    ue ||
      ((ue = Promise.resolve()),
      ue.then(() => {
        ue = null;
      })),
    ue
  );
}
function ye(n, e, t) {
  n.dispatchEvent(Ct(`${e ? "intro" : "outro"}${t}`));
}
const be = new Set();
let W;
function Nt() {
  W = { r: 0, c: [], p: W };
}
function Et() {
  W.r || fe(W.c), (W = W.p);
}
function N(n, e) {
  n && n.i && (be.delete(n), n.i(e));
}
function S(n, e, t, r) {
  if (n && n.o) {
    if (be.has(n)) return;
    be.add(n),
      W.c.push(() => {
        be.delete(n), r && (t && n.d(1), r());
      }),
      n.o(e);
  } else r && r();
}
const Zt = { duration: 0 };
function qe(n, e, t, r) {
  let s = e(n, t, { direction: "both" }),
    o = r ? 0 : 1,
    f = null,
    u = null,
    a = null,
    h;
  function d() {
    a && wt(n, a);
  }
  function V(g, b) {
    const y = g.b - o;
    return (
      (b *= Math.abs(y)),
      {
        a: o,
        b: g.b,
        d: y,
        duration: b,
        start: g.start,
        end: g.start + b,
        group: g.group,
      }
    );
  }
  function v(g) {
    const {
        delay: b = 0,
        duration: y = 300,
        easing: F = Je,
        tick: M = _,
        css: B,
      } = s || Zt,
      k = { start: ht() + b, b: g };
    g || ((k.group = W), (W.r += 1)),
      "inert" in n &&
        (g ? h !== void 0 && (n.inert = h) : ((h = n.inert), (n.inert = !0))),
      f || u
        ? (u = k)
        : (B && (d(), (a = Oe(n, o, g, y, b, F, B))),
          g && M(0, 1),
          (f = V(k, y)),
          he(() => ye(n, g, "start")),
          pt((w) => {
            if (
              (u &&
                w > u.start &&
                ((f = V(u, y)),
                (u = null),
                ye(n, f.b, "start"),
                B && (d(), (a = Oe(n, o, f.b, f.duration, 0, F, s.css)))),
              f)
            ) {
              if (w >= f.end)
                M((o = f.b), 1 - o),
                  ye(n, f.b, "end"),
                  u || (f.b ? d() : --f.group.r || fe(f.group.c)),
                  (f = null);
              else if (w >= f.start) {
                const D = w - f.start;
                (o = f.a + f.d * F(D / f.duration)), M(o, 1 - o);
              }
            }
            return !!(f || u);
          }));
  }
  return {
    run(g) {
      Ve(s)
        ? Mt().then(() => {
            (s = s({ direction: g ? "in" : "out" })), v(g);
          })
        : v(g);
    },
    end() {
      d(), (f = u = null);
    },
  };
}
function ve(n) {
  return (n == null ? void 0 : n.length) !== void 0 ? n : Array.from(n);
}
function X(n) {
  n && n.c();
}
function A(n, e, t) {
  const { fragment: r, after_update: i } = n.$$;
  r && r.m(e, t),
    he(() => {
      const s = n.$$.on_mount.map(Qe).filter(Ve);
      n.$$.on_destroy ? n.$$.on_destroy.push(...s) : fe(s),
        (n.$$.on_mount = []);
    }),
    i.forEach(he);
}
function I(n, e) {
  const t = n.$$;
  t.fragment !== null &&
    (Ft(t.after_update),
    fe(t.on_destroy),
    t.fragment && t.fragment.d(e),
    (t.on_destroy = t.fragment = null),
    (t.ctx = []));
}
function jt(n, e) {
  n.$$.dirty[0] === -1 && (ie.push(n), Vt(), n.$$.dirty.fill(0)),
    (n.$$.dirty[(e / 31) | 0] |= 1 << e % 31);
}
function T(n, e, t, r, i, s, o = null, f = [-1]) {
  const u = me;
  de(n);
  const a = (n.$$ = {
    fragment: null,
    ctx: [],
    props: s,
    update: _,
    not_equal: i,
    bound: Pe(),
    on_mount: [],
    on_destroy: [],
    on_disconnect: [],
    before_update: [],
    after_update: [],
    context: new Map(e.context || (u ? u.$$.context : [])),
    callbacks: Pe(),
    dirty: f,
    skip_bound: !1,
    root: e.target || u.$$.root,
  });
  o && o(a.root);
  let h = !1;
  if (
    ((a.ctx = t
      ? t(n, e.props || {}, (d, V, ...v) => {
          const g = v.length ? v[0] : V;
          return (
            a.ctx &&
              i(a.ctx[d], (a.ctx[d] = g)) &&
              (!a.skip_bound && a.bound[d] && a.bound[d](g), h && jt(n, d)),
            V
          );
        })
      : []),
    a.update(),
    (h = !0),
    fe(a.before_update),
    (a.fragment = r ? r(a.ctx) : !1),
    e.target)
  ) {
    if (e.hydrate) {
      const d = bt(e.target);
      a.fragment && a.fragment.l(d), d.forEach(x);
    } else a.fragment && a.fragment.c();
    e.intro && N(n.$$.fragment), A(n, e.target, e.anchor), rt();
  }
  de(u);
}
class R {
  constructor() {
    ee(this, "$$");
    ee(this, "$$set");
  }
  $destroy() {
    I(this, 1), (this.$destroy = _);
  }
  $on(e, t) {
    if (!Ve(t)) return _;
    const r = this.$$.callbacks[e] || (this.$$.callbacks[e] = []);
    return (
      r.push(t),
      () => {
        const i = r.indexOf(t);
        i !== -1 && r.splice(i, 1);
      }
    );
  }
  $set(e) {
    this.$$set &&
      !ct(e) &&
      ((this.$$.skip_bound = !0), this.$$set(e), (this.$$.skip_bound = !1));
  }
}
const Pt = "4";
typeof window < "u" &&
  (window.__svelte || (window.__svelte = { v: new Set() })).v.add(Pt);
function Ae(n, { delay: e = 0, duration: t = 400, easing: r = Je } = {}) {
  const i = +getComputedStyle(n).opacity;
  return { delay: e, duration: t, easing: r, css: (s) => `opacity: ${s * i}` };
}
const it = () => !window.invokeNative;
class Ot {
  constructor(e, t) {
    ee(this, "action");
    ee(this, "handler");
    (this.action = e), (this.handler = t);
  }
  setHandler(e) {
    this.handler = e;
  }
  observe() {
    const e = (t) => {
      const { action: r, data: i } = t.data;
      r === this.action &&
        this.handler &&
        (it() && console.log("Observed event:", this.action), this.handler(i));
    };
    return (
      window.addEventListener("message", e),
      () => window.removeEventListener("message", e)
    );
  }
}
function Z(n, e) {
  const t = new Ot(n, e),
    r = t.observe();
  return kt(r), { setHandler: (i) => t.setHandler(i) };
}
function Ie(n) {
  let e;
  return {
    c() {
      (e = m("div")),
        (e.innerHTML =
          '<div class="w-[1.375rem] h-[1.375rem] flex-shrink-0 bg-[linear-gradient(180deg,_#fc043c_0%,_#fc043c_100%)] rounded-[0.2rem] border-[#F00] flex items-center justify-center"><h1 class="text-[#FFF] text-center font-[Sora] text-[0.875rem] not-italic font-bold leading-[normal]">E</h1></div> <h1 class="text-[rgba(255,_255,_255,_0.40)] text-center text-[0.875rem] not-italic font-semibold leading-[normal]">Pressione para <span class="text-[#fc043c]">Renascer</span></h1>'),
        l(
          e,
          "class",
          "absolute bottom-[9.06rem] left-[50%] translate-x-[-50%] flex pl-[0.44rem] items-center gap-[.38rem] w-[13.625rem] h-9 flex-shrink-0 rounded outline outline-[.25rem] outline-[rgba(0,0,0,0.40)] bg-[#141414]"
        );
    },
    m(t, r) {
      L(t, e, r);
    },
    d(t) {
      t && x(e);
    },
  };
}
function St(n) {
  let e,
    t = n[0] && Ie();
  return {
    c() {
      t && t.c(), (e = we());
    },
    m(r, i) {
      t && t.m(r, i), L(r, e, i);
    },
    p(r, [i]) {
      r[0]
        ? t || ((t = Ie()), t.c(), t.m(e.parentNode, e))
        : t && (t.d(1), (t = null));
    },
    i: _,
    o: _,
    d(r) {
      r && x(e), t && t.d(r);
    },
  };
}
function Bt(n, e, t) {
  let r;
  return (
    Z("hover", (i) => {
      t(0, (r = i));
    }),
    t(0, (r = !1)),
    [r]
  );
}
class qt extends R {
  constructor(e) {
    super(), T(this, e, Bt, St, q, {});
  }
}
function Te(n, e, t) {
  const r = n.slice();
  return (r[1] = e[t]), r;
}
function At(n) {
  let e,
    t = n[1].id + "",
    r;
  return {
    c() {
      (e = m("h1")),
        (r = $(t)),
        l(
          e,
          "class",
          "text-[rgba(255,_255,_255,_0.20)] text-[1.5625rem] not-italic font-extrabold leading-[normal]"
        );
    },
    m(i, s) {
      L(i, e, s), c(e, r);
    },
    p(i, s) {
      s & 1 && t !== (t = i[1].id + "") && j(r, t);
    },
    d(i) {
      i && x(e);
    },
  };
}
function It(n) {
  let e, t;
  return {
    c() {
      (e = m("img")),
        le(e.src, (t = n[1].icon)) || l(e, "src", t),
        l(e, "alt", "slot"),
        l(e, "class", "w-[2.28rem] h-[2.28rem]");
    },
    m(r, i) {
      L(r, e, i);
    },
    p(r, i) {
      i & 1 && !le(e.src, (t = r[1].icon)) && l(e, "src", t);
    },
    d(r) {
      r && x(e);
    },
  };
}
function Re(n) {
  let e, t;
  function r(o, f) {
    return o[1].icon ? It : At;
  }
  let i = r(n),
    s = i(n);
  return {
    c() {
      (e = m("div")),
        s.c(),
        (t = C()),
        l(
          e,
          "class",
          "w-[4.7rem] h-[3.8rem] flex-shrink-0 rounded-md outline outline-[.25rem] outline-[rgba(0,0,0,0.40)] bg-[#141414] flex items-center justify-center"
        );
    },
    m(o, f) {
      L(o, e, f), s.m(e, null), c(e, t);
    },
    p(o, f) {
      i === (i = r(o)) && s
        ? s.p(o, f)
        : (s.d(1), (s = i(o)), s && (s.c(), s.m(e, t)));
    },
    d(o) {
      o && x(e), s.d();
    },
  };
}
function Tt(n) {
  let e,
    t = ve(n[0]),
    r = [];
  for (let i = 0; i < t.length; i += 1) r[i] = Re(Te(n, t, i));
  return {
    c() {
      e = m("div");
      for (let i = 0; i < r.length; i += 1) r[i].c();
      l(
        e,
        "class",
        "absolute bottom-[1.5rem] right-[1.75rem] w-[21rem] flex items-center gap-3 overflow-visible"
      );
    },
    m(i, s) {
      L(i, e, s);
      for (let o = 0; o < r.length; o += 1) r[o] && r[o].m(e, null);
    },
    p(i, [s]) {
      if (s & 1) {
        t = ve(i[0]);
        let o;
        for (o = 0; o < t.length; o += 1) {
          const f = Te(i, t, o);
          r[o] ? r[o].p(f, s) : ((r[o] = Re(f)), r[o].c(), r[o].m(e, null));
        }
        for (; o < r.length; o += 1) r[o].d(1);
        r.length = t.length;
      }
    },
    i: _,
    o: _,
    d(i) {
      i && x(e), nt(r, i);
    },
  };
}
function Rt(n, e, t) {
  let {
    slots: r = [
      { id: 1, icon: null },
      { id: 2, icon: null },
      { id: 3, icon: null },
      { id: 4, icon: null },
    ],
  } = e;
  return (
    Z("setHotbar", (i) => {
      t(0, (r = i));
    }),
    (n.$$set = (i) => {
      "slots" in i && t(0, (r = i.slots));
    }),
    [r]
  );
}
class Dt extends R {
  constructor(e) {
    super(), T(this, e, Rt, Tt, q, { slots: 0 });
  }
}
function Kt(n) {
  let e, t, r, i, s, o, f, u;
  return {
    c() {
      (e = m("div")),
        (t = P("svg")),
        (r = P("path")),
        (i = P("path")),
        (s = P("path")),
        (o = C()),
        (f = m("h1")),
        (u = $(n[0])),
        l(
          r,
          "d",
          "M26.2259 0.877968C27.3439 0.324678 28.6561 0.324677 29.7741 0.877967L50.0228 10.8985C51.3861 11.5731 52.2487 12.9625 52.2487 14.4835V33.5165C52.2487 35.0375 51.3861 36.4269 50.0228 37.1015L29.7741 47.122C28.6561 47.6753 27.3439 47.6753 26.2259 47.122L5.97716 37.1015C4.61394 36.4269 3.75129 35.0375 3.75129 33.5165V14.4835C3.75129 12.9625 4.61394 11.5731 5.97716 10.8985L26.2259 0.877968Z"
        ),
        l(r, "fill", "#fc043c"),
        l(r, "fill-opacity", "0.15"),
        l(
          i,
          "d",
          "M26.6689 1.77441C27.5075 1.35945 28.4925 1.35945 29.3311 1.77441L49.5791 11.7949C50.6015 12.3009 51.249 13.3427 51.249 14.4834V33.5166C51.249 34.6573 50.6015 35.6991 49.5791 36.2051L29.3311 46.2256C28.4925 46.6406 27.5075 46.6406 26.6689 46.2256L6.4209 36.2051C5.39851 35.6991 4.75102 34.6573 4.75098 33.5166V14.4834C4.75102 13.3427 5.39852 12.3009 6.4209 11.7949L26.6689 1.77441Z"
        ),
        l(i, "stroke", "white"),
        l(i, "stroke-opacity", "0.15"),
        l(i, "stroke-width", "2"),
        l(s, "opacity", "0.15"),
        l(
          s,
          "d",
          "M28 33.8182C29.2893 33.8182 30.5661 33.5642 31.7573 33.0708C32.9485 32.5774 34.0308 31.8542 34.9425 30.9425C35.8542 30.0308 36.5774 28.9485 37.0708 27.7573C37.5642 26.5661 37.8182 25.2893 37.8182 24C37.8182 22.7107 37.5642 21.4339 37.0708 20.2427C36.5774 19.0515 35.8542 17.9692 34.9425 17.0575C34.0308 16.1458 32.9485 15.4226 31.7573 14.9292C30.5661 14.4358 29.2893 14.1818 28 14.1818C25.3961 14.1818 22.8988 15.2162 21.0575 17.0575C19.2162 18.8988 18.1818 21.3961 18.1818 24C18.1818 26.6039 19.2162 29.1012 21.0575 30.9425C22.8988 32.7838 25.3961 33.8182 28 33.8182ZM40 24C40 30.6273 34.6273 36 28 36C21.3727 36 16 30.6273 16 24C16 17.3727 21.3727 12 28 12C34.6273 12 40 17.3727 40 24ZM31.2727 28.8153L26.9091 24.4516V16.9091H29.0909V23.5484L32.8153 27.2727L31.2727 28.8153Z"
        ),
        l(s, "fill", "white"),
        l(t, "xmlns", "http://www.w3.org/2000/svg"),
        l(t, "width", "56"),
        l(t, "height", "48"),
        l(t, "viewBox", "0 0 56 48"),
        l(t, "fill", "none"),
        l(f, "class", "absolute font-bold text-white text-[0.875rem]"),
        l(
          e,
          "class",
          "w-[3.5rem] h-[3rem] flex items-center justify-center relative"
        );
    },
    m(a, h) {
      L(a, e, h), c(e, t), c(t, r), c(t, i), c(t, s), c(e, o), c(e, f), c(f, u);
    },
    p(a, [h]) {
      h & 1 && j(u, a[0]);
    },
    i: _,
    o: _,
    d(a) {
      a && x(e);
    },
  };
}
function Xt(n, e, t) {
  let r;
  return (
    Z("temp", (i) => {
      t(0, (r = i));
    }),
    t(0, (r = 0)),
    [r]
  );
}
class zt extends R {
  constructor(e) {
    super(), T(this, e, Xt, Kt, q, {});
  }
}
function Gt(n) {
  let e, t, r, i, s, o, f, u;
  return {
    c() {
      (e = m("div")),
        (t = P("svg")),
        (r = P("path")),
        (i = P("path")),
        (s = P("path")),
        (o = C()),
        (f = m("h1")),
        (u = $(n[0])),
        l(
          r,
          "d",
          "M26.2259 0.877968C27.3439 0.324678 28.6561 0.324677 29.7741 0.877967L50.0228 10.8985C51.3861 11.5731 52.2487 12.9625 52.2487 14.4835V33.5165C52.2487 35.0375 51.3861 36.4269 50.0228 37.1015L29.7741 47.122C28.6561 47.6753 27.3439 47.6753 26.2259 47.122L5.97716 37.1015C4.61394 36.4269 3.75129 35.0375 3.75129 33.5165V14.4835C3.75129 12.9625 4.61394 11.5731 5.97716 10.8985L26.2259 0.877968Z"
        ),
        l(r, "fill", "#fc043c"),
        l(r, "fill-opacity", "0.15"),
        l(
          i,
          "d",
          "M26.6689 1.77441C27.5075 1.35945 28.4925 1.35945 29.3311 1.77441L49.5791 11.7949C50.6015 12.3009 51.249 13.3427 51.249 14.4834V33.5166C51.249 34.6573 50.6015 35.6991 49.5791 36.2051L29.3311 46.2256C28.4925 46.6406 27.5075 46.6406 26.6689 46.2256L6.4209 36.2051C5.39851 35.6991 4.75102 34.6573 4.75098 33.5166V14.4834C4.75102 13.3427 5.39852 12.3009 6.4209 11.7949L26.6689 1.77441Z"
        ),
        l(i, "stroke", "white"),
        l(i, "stroke-opacity", "0.15"),
        l(i, "stroke-width", "2"),
        l(s, "opacity", "0.15"),
        l(
          s,
          "d",
          "M26.7 12V14.3805C24.412 14.6372 22.2853 15.5594 20.6545 17.002C19.0236 18.4447 17.9812 20.326 17.691 22.35H15V24.65H17.691C17.9812 26.674 19.0236 28.5553 20.6545 29.998C22.2853 31.4406 24.412 32.3628 26.7 32.6195V35H29.3V32.6195C31.588 32.3628 33.7147 31.4406 35.3455 29.998C36.9764 28.5553 38.0188 26.674 38.309 24.65H41V22.35H38.309C38.0188 20.326 36.9764 18.4447 35.3455 17.002C33.7147 15.5594 31.588 14.6372 29.3 14.3805V12M26.7 16.692V18.9H29.3V16.7035C32.55 17.175 35.15 19.475 35.696 22.35H33.2V24.65H35.683C35.15 27.525 32.55 29.825 29.3 30.308V28.1H26.7V30.2965C23.45 29.825 20.85 27.525 20.304 24.65H22.8V22.35H20.317C20.85 19.475 23.45 17.175 26.7 16.692ZM28 22.35C27.6552 22.35 27.3246 22.4712 27.0808 22.6868C26.837 22.9025 26.7 23.195 26.7 23.5C26.7 23.805 26.837 24.0975 27.0808 24.3132C27.3246 24.5288 27.6552 24.65 28 24.65C28.3448 24.65 28.6754 24.5288 28.9192 24.3132C29.163 24.0975 29.3 23.805 29.3 23.5C29.3 23.195 29.163 22.9025 28.9192 22.6868C28.6754 22.4712 28.3448 22.35 28 22.35Z"
        ),
        l(s, "fill", "white"),
        l(t, "xmlns", "http://www.w3.org/2000/svg"),
        l(t, "width", "56"),
        l(t, "height", "48"),
        l(t, "viewBox", "0 0 56 48"),
        l(t, "fill", "none"),
        l(f, "class", "absolute font-bold text-white text-[0.875rem]"),
        l(
          e,
          "class",
          "w-[3.5rem] h-[3rem] flex items-center justify-center relative"
        );
    },
    m(a, h) {
      L(a, e, h), c(e, t), c(t, r), c(t, i), c(t, s), c(e, o), c(e, f), c(f, u);
    },
    p(a, [h]) {
      h & 1 && j(u, a[0]);
    },
    i: _,
    o: _,
    d(a) {
      a && x(e);
    },
  };
}
function Ut(n, e, t) {
  let r;
  return (
    Z("kill", (i) => {
      t(0, (r = i));
    }),
    t(0, (r = 0)),
    [r]
  );
}
class Jt extends R {
  constructor(e) {
    super(), T(this, e, Ut, Gt, q, {});
  }
}
function Qt(n) {
  let e, t, r, i, s, o, f, u;
  return {
    c() {
      (e = m("div")),
        (t = P("svg")),
        (r = P("path")),
        (i = P("path")),
        (s = P("path")),
        (o = C()),
        (f = m("h1")),
        (u = $(n[0])),
        l(
          r,
          "d",
          "M26.2259 0.877968C27.3439 0.324678 28.6561 0.324677 29.7741 0.877967L50.0228 10.8985C51.3861 11.5731 52.2487 12.9625 52.2487 14.4835V33.5165C52.2487 35.0375 51.3861 36.4269 50.0228 37.1015L29.7741 47.122C28.6561 47.6753 27.3439 47.6753 26.2259 47.122L5.97716 37.1015C4.61394 36.4269 3.75129 35.0375 3.75129 33.5165V14.4835C3.75129 12.9625 4.61394 11.5731 5.97716 10.8985L26.2259 0.877968Z"
        ),
        l(r, "fill", "#fc043c"),
        l(r, "fill-opacity", "0.15"),
        l(
          i,
          "d",
          "M26.6689 1.77441C27.5075 1.35945 28.4925 1.35945 29.3311 1.77441L49.5791 11.7949C50.6015 12.3009 51.249 13.3427 51.249 14.4834V33.5166C51.249 34.6573 50.6015 35.6991 49.5791 36.2051L29.3311 46.2256C28.4925 46.6406 27.5075 46.6406 26.6689 46.2256L6.4209 36.2051C5.39851 35.6991 4.75102 34.6573 4.75098 33.5166V14.4834C4.75102 13.3427 5.39852 12.3009 6.4209 11.7949L26.6689 1.77441Z"
        ),
        l(i, "stroke", "white"),
        l(i, "stroke-opacity", "0.15"),
        l(i, "stroke-width", "2"),
        l(s, "opacity", "0.15"),
        l(
          s,
          "d",
          "M28 22C29.167 22 30.2861 21.5786 31.1113 20.8284C31.9364 20.0783 32.4 19.0609 32.4 18C32.4 16.9391 31.9364 15.9217 31.1113 15.1716C30.2861 14.4214 29.167 14 28 14C26.833 14 25.7139 14.4214 24.8887 15.1716C24.0636 15.9217 23.6 16.9391 23.6 18C23.6 19.0609 24.0636 20.0783 24.8887 20.8284C25.7139 21.5786 26.833 22 28 22ZM20.85 25C21.5793 25 22.2788 24.7366 22.7945 24.2678C23.3103 23.7989 23.6 23.163 23.6 22.5C23.6 21.837 23.3103 21.2011 22.7945 20.7322C22.2788 20.2634 21.5793 20 20.85 20C20.1207 20 19.4212 20.2634 18.9055 20.7322C18.3897 21.2011 18.1 21.837 18.1 22.5C18.1 23.163 18.3897 23.7989 18.9055 24.2678C19.4212 24.7366 20.1207 25 20.85 25ZM37.9 22.5C37.9 23.163 37.6103 23.7989 37.0945 24.2678C36.5788 24.7366 35.8793 25 35.15 25C34.4207 25 33.7212 24.7366 33.2055 24.2678C32.6897 23.7989 32.4 23.163 32.4 22.5C32.4 21.837 32.6897 21.2011 33.2055 20.7322C33.7212 20.2634 34.4207 20 35.15 20C35.8793 20 36.5788 20.2634 37.0945 20.7322C37.6103 21.2011 37.9 21.837 37.9 22.5ZM28 23C29.4587 23 30.8576 23.5268 31.8891 24.4645C32.9205 25.4021 33.5 26.6739 33.5 28V34H22.5V28C22.5 26.6739 23.0795 25.4021 24.1109 24.4645C25.1424 23.5268 26.5413 23 28 23ZM20.3 28C20.3 27.307 20.41 26.638 20.6168 26.006L20.4298 26.02C19.487 26.1141 18.6155 26.5213 17.9826 27.1635C17.3496 27.8057 16.9998 28.6377 17 29.5V34H20.3V28ZM39 34V29.5C39.0001 28.6084 38.6259 27.7503 37.9538 27.101C37.2816 26.4516 36.3622 26.06 35.3832 26.006C35.5889 26.638 35.7 27.307 35.7 28V34H39Z"
        ),
        l(s, "fill", "white"),
        l(t, "xmlns", "http://www.w3.org/2000/svg"),
        l(t, "width", "56"),
        l(t, "height", "48"),
        l(t, "viewBox", "0 0 56 48"),
        l(t, "fill", "none"),
        l(f, "class", "absolute font-bold text-white text-[0.875rem]"),
        l(
          e,
          "class",
          "w-[3.5rem] h-[3rem] flex items-center justify-center relative"
        );
    },
    m(a, h) {
      L(a, e, h), c(e, t), c(t, r), c(t, i), c(t, s), c(e, o), c(e, f), c(f, u);
    },
    p(a, [h]) {
      h & 1 && j(u, a[0]);
    },
    i: _,
    o: _,
    d(a) {
      a && x(e);
    },
  };
}
function Wt(n, e, t) {
  let r;
  return (
    Z("players", (i) => {
      t(0, (r = i));
    }),
    t(0, (r = 0)),
    [r]
  );
}
class Yt extends R {
  constructor(e) {
    super(), T(this, e, Wt, Qt, q, {});
  }
}
const re = [];
function Me(n, e = _) {
  let t;
  const r = new Set();
  function i(f) {
    if (q(n, f) && ((n = f), t)) {
      const u = !re.length;
      for (const a of r) a[1](), re.push(a, n);
      if (u) {
        for (let a = 0; a < re.length; a += 2) re[a][0](re[a + 1]);
        re.length = 0;
      }
    }
  }
  function s(f) {
    i(f(n));
  }
  function o(f, u = _) {
    const a = [f, u];
    return (
      r.add(a),
      r.size === 1 && (t = e(i, s) || _),
      f(n),
      () => {
        r.delete(a), r.size === 0 && t && (t(), (t = null));
      }
    );
  }
  return { set: i, update: s, subscribe: o };
}
const Le = Me({ xp: 0, xpMax: 0, visible: !1 });
function en(n, e = 0) {
  Le.set({ xp: n, xpMax: e, visible: !0 }),
    setTimeout(() => {
      Le.update((t) => ({ ...t, visible: !1 }));
    }, 2e3);
}
function De(n) {
  let e, t, r, i, s, o, f;
  return {
    c() {
      (e = m("div")),
        (t = m("div")),
        (r = m("h1")),
        (i = $("+ ")),
        (s = m("span")),
        (o = $(n[1])),
        (f = $(" XP")),
        l(
          r,
          "class",
          "text-[#FFF] text-[1rem] not-italic font-extrabold leading-[normal] gang"
        ),
        l(
          t,
          "class",
          "w-[8.75rem] h-8 flex-shrink-0 rounded-[0.3125rem] border-[.0625rem] border-solid border-[rgba(255,255,255,0.06)] bg-[rgba(0,0,0,0.40)] flex items-center justify-center"
        ),
        l(
          e,
          "class",
          "flex flex-col items-center gap-2 absolute bottom-[13.5rem] left-1/2 translate-x-[-50%]"
        );
    },
    m(u, a) {
      L(u, e, a), c(e, t), c(t, r), c(r, i), c(r, s), c(s, o), c(r, f);
    },
    p(u, a) {
      a & 2 && j(o, u[1]);
    },
    d(u) {
      u && x(e);
    },
  };
}
function tn(n) {
  let e,
    t = n[0] && De(n);
  return {
    c() {
      t && t.c(), (e = we());
    },
    m(r, i) {
      t && t.m(r, i), L(r, e, i);
    },
    p(r, [i]) {
      r[0]
        ? t
          ? t.p(r, i)
          : ((t = De(r)), t.c(), t.m(e.parentNode, e))
        : t && (t.d(1), (t = null));
    },
    i: _,
    o: _,
    d(r) {
      r && x(e), t && t.d(r);
    },
  };
}
function nn(n, e, t) {
  let r, i, s;
  He(n, Le, (f) => t(2, (s = f)));
  function o(f) {
    en(f);
  }
  return (
    Z("kill2", (f) => {
      o(f.xp);
    }),
    (n.$$.update = () => {
      n.$$.dirty & 4 && t(1, (r = s.xp)),
        n.$$.dirty & 4 && t(0, (i = s.visible));
    }),
    [i, r, s]
  );
}
class rn extends R {
  constructor(e) {
    super(), T(this, e, nn, tn, q, {});
  }
}
function sn(n) {
  let e, t, r, i, s;
  return {
    c() {
      (e = m("div")),
        (t = m("h1")),
        (r = $("Level: ")),
        (i = m("span")),
        (s = $(n[0])),
        l(i, "class", "text-white"),
        l(
          t,
          "class",
          "text-[rgba(255,_255,_255,_0.50)] text-[0.875rem] not-italic font-semibold leading-[normal] gang"
        ),
        l(
          e,
          "class",
          "absolute bottom-[14rem] right-[1.75rem] w-[6.5rem] h-[2.1875rem] flex-shrink-0 rounded-md outline outline-[.2rem] outline-[rgba(0,0,0,0.40)] bg-[#141414] flex items-center justify-center"
        );
    },
    m(o, f) {
      L(o, e, f), c(e, t), c(t, r), c(t, i), c(i, s);
    },
    p(o, [f]) {
      f & 1 && j(s, o[0]);
    },
    i: _,
    o: _,
    d(o) {
      o && x(e);
    },
  };
}
function ln(n, e, t) {
  let r;
  return (
    Z("level", (i) => {
      t(0, (r = i));
    }),
    t(0, (r = 0)),
    [r]
  );
}
class on extends R {
  constructor(e) {
    super(), T(this, e, ln, sn, q, {});
  }
}
function cn(n) {
  let e,
    t,
    r,
    i,
    s,
    o,
    f,
    u,
    a,
    h,
    d,
    V,
    v,
    g,
    b,
    y,
    F,
    M,
    B,
    k,
    w,
    D,
    H,
    E,
    O,
    Y,
    U,
    J,
    p,
    z,
    Ee,
    Ze,
    te,
    pe,
    ae,
    je,
    Q,
    ge;
  return {
    c() {
      (e = m("div")),
        (t = m("div")),
        (r = m("img")),
        (s = C()),
        (o = m("div")),
        (f = m("h1")),
        (u = $(n[4])),
        (a = m("span")),
        (h = $("#")),
        (d = $(n[3])),
        (V = C()),
        (v = m("h1")),
        (g = $("Gang: ")),
        (b = m("span")),
        (y = $('"')),
        (F = $(n[5])),
        (M = $('"')),
        (B = C()),
        (k = m("div")),
        (w = m("div")),
        (D = m("div")),
        (H = m("div")),
        (E = C()),
        (O = m("h1")),
        (Y = $(n[1])),
        (U = $("/")),
        (J = $(n[0])),
        (p = C()),
        (z = m("img")),
        (Ze = C()),
        (te = m("div")),
        (pe = m("div")),
        (ae = m("div")),
        (je = C()),
        (Q = P("svg")),
        (ge = P("path")),
        l(
          r,
          "class",
          "w-[3.7rem] h-[3.7rem] border-[.0625rem] border-solid border-[rgba(255,255,255,0.04)] rounded-[.3125rem]"
        ),
        le(r.src, (i = n[7])) || l(r, "src", i),
        l(r, "alt", ""),
        l(a, "class", "text-[#ffffff50]"),
        l(
          f,
          "class",
          "text-[#FFF] text-[0.75rem] not-italic font-bold leading-[normal]"
        ),
        l(b, "class", "text-[#fc043c]"),
        l(
          v,
          "class",
          "text-[#FFF] text-[0.75rem] not-italic font-bold leading-[normal]"
        ),
        l(o, "class", "flex flex-col gap-[.5rem]"),
        l(t, "class", "flex items-center gap-[.8rem] pt-[0.63rem]"),
        l(
          H,
          "class",
          "h-[0.4375rem] flex-shrink-0 rounded-[0.9375rem] bg-white transition-all duration-300"
        ),
        se(H, "width", n[2] + "%"),
        l(
          D,
          "class",
          "w-[18.25rem] h-[0.4375rem] flex-shrink-0 rounded-[0.9375rem] border-[.0625rem] border-solid border-[rgba(255,255,255,0.02)] bg-[rgba(255,_255,_255,_0.02)]"
        ),
        l(
          O,
          "class",
          "text-[#FFF] text-[0.6275rem] not-italic font-bold leading-[normal] absolute right-[1.325rem] top-[-.7875rem]"
        ),
        l(z, "class", "w-[.9375rem] h-[.625rem]"),
        le(z.src, (Ee = "XP.svg")) || l(z, "src", Ee),
        l(z, "alt", ""),
        l(
          w,
          "class",
          "flex items-center gap-[.2rem] relative overflow-visible"
        ),
        l(
          ae,
          "class",
          "h-[0.4375rem] flex-shrink-0 rounded-[0.9375rem] bg-[rgba(255,4,60,1)] transition-all duration-300"
        ),
        se(ae, "width", n[6] + "%"),
        l(
          pe,
          "class",
          "w-[18.25rem] h-[0.625rem] flex-shrink-0 rounded-[0.9375rem] border-[.0625rem] border-solid border-[rgba(255,255,255,0.02)] bg-[rgba(255,_255,_255,_0.02)]"
        ),
        l(
          ge,
          "d",
          "M14.25 4.37459H11.295C11.2427 4.36882 11.1898 4.36882 11.1375 4.37459H11.01C10.9703 4.39256 10.9327 4.41348 10.8975 4.43709C10.856 4.46041 10.816 4.48544 10.7775 4.5121C10.7525 4.53766 10.7299 4.56483 10.71 4.59335C10.6756 4.63269 10.6454 4.67453 10.62 4.71836L9.42 7.47482L6.2925 0.411796C6.23995 0.291131 6.14409 0.186876 6.01796 0.1132C5.89182 0.0395237 5.74153 0 5.5875 0C5.43347 0 5.28317 0.0395237 5.15704 0.1132C5.03091 0.186876 4.93505 0.291131 4.8825 0.411796L3.15 4.37459H0.75C0.551088 4.37459 0.360322 4.44044 0.21967 4.55766C0.0790176 4.67488 0 4.83386 0 4.99963C0 5.16541 0.0790176 5.32439 0.21967 5.44161C0.360322 5.55883 0.551088 5.62468 0.75 5.62468H3.975C4.01727 5.60704 4.05745 5.58611 4.095 5.56217C4.13648 5.53886 4.17653 5.51382 4.215 5.48717L4.2825 5.40591C4.31825 5.36731 4.34845 5.32536 4.3725 5.2809L5.5875 2.44945L8.7075 9.58747C8.75991 9.70827 8.8557 9.81269 8.98185 9.8865C9.10799 9.96031 9.25836 9.99995 9.4125 10C9.56664 9.99995 9.71701 9.96031 9.84315 9.8865C9.9693 9.81269 10.0651 9.70827 10.1175 9.58747L11.8425 5.62468H14.25C14.4489 5.62468 14.6397 5.55883 14.7803 5.44161C14.921 5.32439 15 5.16541 15 4.99963C15 4.83386 14.921 4.67488 14.7803 4.55766C14.6397 4.44044 14.4489 4.37459 14.25 4.37459Z"
        ),
        l(ge, "fill", "#fc043c"),
        l(Q, "xmlns", "http://www.w3.org/2000/svg"),
        l(Q, "width", "15"),
        l(Q, "height", "10"),
        l(Q, "class", "w-[.9375rem] h-[.625rem]"),
        l(Q, "viewBox", "0 0 15 10"),
        l(Q, "fill", "none"),
        l(te, "class", "flex items-center gap-[.2rem]"),
        l(
          k,
          "class",
          "flex flex-col items-center gap-[.35rem] pt-[.37rem] overflow-visible"
        ),
        l(
          e,
          "class",
          "absolute bottom-[6rem] right-[1.75rem] w-[21rem] h-[7rem] flex-shrink-0 rounded-md outline outline-[.25rem] outline-[rgba(0,0,0,0.40)] bg-[#141414] flex flex-col items-start pl-[0.94rem]"
        );
    },
    m(K, G) {
      L(K, e, G),
        c(e, t),
        c(t, r),
        c(t, s),
        c(t, o),
        c(o, f),
        c(f, u),
        c(f, a),
        c(a, h),
        c(a, d),
        c(o, V),
        c(o, v),
        c(v, g),
        c(v, b),
        c(b, y),
        c(b, F),
        c(b, M),
        c(e, B),
        c(e, k),
        c(k, w),
        c(w, D),
        c(D, H),
        c(w, E),
        c(w, O),
        c(O, Y),
        c(O, U),
        c(O, J),
        c(w, p),
        c(w, z),
        c(k, Ze),
        c(k, te),
        c(te, pe),
        c(pe, ae),
        c(te, je),
        c(te, Q),
        c(Q, ge);
    },
    p(K, [G]) {
      G & 128 && !le(r.src, (i = K[7])) && l(r, "src", i),
        G & 16 && j(u, K[4]),
        G & 8 && j(d, K[3]),
        G & 32 && j(F, K[5]),
        G & 4 && se(H, "width", K[2] + "%"),
        G & 2 && j(Y, K[1]),
        G & 1 && j(J, K[0]),
        G & 64 && se(ae, "width", K[6] + "%");
    },
    i: _,
    o: _,
    d(K) {
      K && x(e);
    },
  };
}
function fn(n, e, t) {
  let r, i, s, o, f, u, a, h;
  return (
    Z("setAvatar", (d) => {
      t(7, (r = d));
    }),
    Z("health", (d) => {
      t(6, (h = d));
    }),
    Z("setGang", (d) => {
      t(5, (i = d));
    }),
    Z("setName", (d) => {
      t(4, (s = d));
    }),
    Z("setId", (d) => {
      t(3, (o = d));
    }),
    Z("ui:setXp", (d) => {
      t(1, (f = d.xp)),
        t(0, (u = d.xpMax)),
        t(2, (a = Math.min((f / u) * 100, 100)));
    }),
    t(7, (r = "avatar.gif")),
    t(5, (i = "Nenhuma")),
    t(4, (s = "None")),
    t(3, (o = "0")),
    t(1, (f = 0)),
    t(0, (u = 0)),
    t(2, (a = 0)),
    t(6, (h = 0)),
    [u, f, a, o, s, i, h, r]
  );
}
class an extends R {
  constructor(e) {
    super(), T(this, e, fn, cn, q, {});
  }
}
const Ne = Me({ notifications: [] });
let un = 1;
function dn(n, e, t, r) {
  const i = {
    id: `kill_${un++}`,
    id1: n,
    name1: e,
    id2: t,
    name2: r,
    timestamp: Date.now(),
  };
  Ne.update((s) => ({ notifications: [...s.notifications, i] })),
    setTimeout(() => {
      mn(i.id);
    }, 5e3);
}
function mn(n) {
  Ne.update((e) => ({
    notifications: e.notifications.filter((t) => t.id !== n),
  }));
}
function Ke(n, e, t) {
  const r = n.slice();
  return (r[1] = e[t]), r;
}
function Xe(n) {
  let e,
    t,
    r,
    i = n[1].id1 + "",
    s,
    o,
    f,
    u = n[1].name1 + "",
    a,
    h,
    d,
    V,
    v,
    g,
    b = n[1].name2 + "",
    y,
    F,
    M,
    B,
    k = n[1].id2 + "",
    w,
    D;
  return {
    c() {
      (e = m("div")),
        (t = m("div")),
        (r = m("h1")),
        (s = $(i)),
        (o = C()),
        (f = m("h1")),
        (a = $(u)),
        (h = C()),
        (d = P("svg")),
        (V = P("path")),
        (v = C()),
        (g = m("h1")),
        (y = $(b)),
        (F = C()),
        (M = m("div")),
        (B = m("h1")),
        (w = $(k)),
        (D = C()),
        l(
          r,
          "class",
          "text-[#FFF] text-[0.6875rem] not-italic font-semibold leading-[normal] text-center"
        ),
        l(
          t,
          "class",
          "px-[0.44rem] h-[0.8125rem] flex-shrink-0 bg-[#F00] flex items-center justify-center rounded-[0.13rem]"
        ),
        l(
          f,
          "class",
          "text-[#FFF] text-[0.6875rem] not-italic font-semibold leading-[normal] text-center"
        ),
        l(
          V,
          "d",
          "M7.2 0V1.656C5.79198 1.83455 4.48326 2.47608 3.47967 3.47967C2.47608 4.48326 1.83455 5.79198 1.656 7.2H0V8.8H1.656C1.83455 10.208 2.47608 11.5167 3.47967 12.5203C4.48326 13.5239 5.79198 14.1654 7.2 14.344V16H8.8V14.344C10.208 14.1654 11.5167 13.5239 12.5203 12.5203C13.5239 11.5167 14.1654 10.208 14.344 8.8H16V7.2H14.344C14.1654 5.79198 13.5239 4.48326 12.5203 3.47967C11.5167 2.47608 10.208 1.83455 8.8 1.656V0M7.2 3.264V4.8H8.8V3.272C10.8 3.6 12.4 5.2 12.736 7.2H11.2V8.8H12.728C12.4 10.8 10.8 12.4 8.8 12.736V11.2H7.2V12.728C5.2 12.4 3.6 10.8 3.264 8.8H4.8V7.2H3.272C3.6 5.2 5.2 3.6 7.2 3.264ZM8 7.2C7.78783 7.2 7.58434 7.28429 7.43431 7.43431C7.28429 7.58434 7.2 7.78783 7.2 8C7.2 8.21217 7.28429 8.41566 7.43431 8.56569C7.58434 8.71571 7.78783 8.8 8 8.8C8.21217 8.8 8.41566 8.71571 8.56569 8.56569C8.71571 8.41566 8.8 8.21217 8.8 8C8.8 7.78783 8.71571 7.58434 8.56569 7.43431C8.41566 7.28429 8.21217 7.2 8 7.2Z"
        ),
        l(V, "fill", "#fc043c"),
        l(d, "xmlns", "http://www.w3.org/2000/svg"),
        l(d, "width", "16"),
        l(d, "height", "16"),
        l(d, "class", "flex-shrink-0 w-4 h-4"),
        l(d, "viewBox", "0 0 16 16"),
        l(d, "fill", "none"),
        l(
          g,
          "class",
          "text-[#FFF] text-[0.6875rem] not-italic font-semibold leading-[normal] text-center"
        ),
        l(
          B,
          "class",
          "text-[#FFF] text-[0.6875rem] not-italic font-semibold leading-[normal] text-center"
        ),
        l(
          M,
          "class",
          "px-[0.44rem] h-[0.8125rem] flex-shrink-0 bg-[#F00] flex items-center justify-center rounded-[0.13rem]"
        ),
        se(
          e,
          "background",
          "linear-gradient(88deg, rgba(252, 4, 60, 0.20) 5.73%, rgba(0, 0, 0, 0.20) 100%), rgba(5, 5, 5, 0.55)"
        ),
        se(e, "box-shadow", "0 0 21px 0 rgba(30, 30, 30, 0.15)"),
        l(
          e,
          "class",
          "px-[0.63rem] h-7 flex-shrink-0 rounded-sm flex items-center justify-start pl-[0.63rem] gap-[0.69rem]"
        );
    },
    m(H, E) {
      L(H, e, E),
        c(e, t),
        c(t, r),
        c(r, s),
        c(e, o),
        c(e, f),
        c(f, a),
        c(e, h),
        c(e, d),
        c(d, V),
        c(e, v),
        c(e, g),
        c(g, y),
        c(e, F),
        c(e, M),
        c(M, B),
        c(B, w),
        c(e, D);
    },
    p(H, E) {
      E & 1 && i !== (i = H[1].id1 + "") && j(s, i),
        E & 1 && u !== (u = H[1].name1 + "") && j(a, u),
        E & 1 && b !== (b = H[1].name2 + "") && j(y, b),
        E & 1 && k !== (k = H[1].id2 + "") && j(w, k);
    },
    d(H) {
      H && x(e);
    },
  };
}
function hn(n) {
  let e,
    t = ve(n[0].notifications),
    r = [];
  for (let i = 0; i < t.length; i += 1) r[i] = Xe(Ke(n, t, i));
  return {
    c() {
      e = m("div");
      for (let i = 0; i < r.length; i += 1) r[i].c();
      l(
        e,
        "class",
        "absolute right-[1.75rem] top-[28.75rem] flex flex-col items-center justify-center gap-[0.69rem]"
      );
    },
    m(i, s) {
      L(i, e, s);
      for (let o = 0; o < r.length; o += 1) r[o] && r[o].m(e, null);
    },
    p(i, [s]) {
      if (s & 1) {
        t = ve(i[0].notifications);
        let o;
        for (o = 0; o < t.length; o += 1) {
          const f = Ke(i, t, o);
          r[o] ? r[o].p(f, s) : ((r[o] = Xe(f)), r[o].c(), r[o].m(e, null));
        }
        for (; o < r.length; o += 1) r[o].d(1);
        r.length = t.length;
      }
    },
    i: _,
    o: _,
    d(i) {
      i && x(e), nt(r, i);
    },
  };
}
function pn(n, e, t) {
  let r;
  return (
    He(n, Ne, (i) => t(0, (r = i))),
    Z("addKillNotification", (i) => {
      dn(i.id1, i.name1, i.id2, i.name2);
    }),
    [r]
  );
}
class gn extends R {
  constructor(e) {
    super(), T(this, e, pn, hn, q, {});
  }
}
function ze(n) {
  let e,
    t,
    r,
    i,
    s,
    o = n[0].message + "",
    f,
    u,
    a;
  return {
    c() {
      (e = m("div")),
        (t = m("div")),
        (r = m("h1")),
        (r.textContent = "CONVITE"),
        (i = C()),
        (s = m("h1")),
        (f = $(o)),
        (u = C()),
        (a = m("div")),
        (a.innerHTML =
          '<img class="w-[1.25rem] h-[1.25rem]" src="I.svg" alt=""/> <img class="w-[1.25rem] h-[1.25rem]" src="I2.svg" alt=""/>'),
        l(r, "class", "text-[#FFF] text-[0.5625rem] not-italic font-bold"),
        l(
          s,
          "class",
          "text-[#B3B3B3] text-[0.5625rem] not-italic w-[12.875rem] whitespace-wrap font-bold"
        ),
        l(
          t,
          "class",
          "w-[14.25rem] rounded border-[.0625rem] border-solid border-[rgba(54,54,54,0.30)] bg-[#141414] flex flex-col items-start justify-start py-[0.44rem] pl-[1rem] gap-[0.37rem]"
        ),
        l(a, "class", "flex flex-col gap-[0.37rem]"),
        l(
          e,
          "class",
          "absolute right-[1.75rem] top-[35.38rem] flex items-center justify-center gap-[0.5rem]"
        );
    },
    m(h, d) {
      L(h, e, d), c(e, t), c(t, r), c(t, i), c(t, s), c(s, f), c(e, u), c(e, a);
    },
    p(h, d) {
      d & 1 && o !== (o = h[0].message + "") && j(f, o);
    },
    d(h) {
      h && x(e);
    },
  };
}
function _n(n) {
  let e,
    t = n[0].visible && ze(n);
  return {
    c() {
      t && t.c(), (e = we());
    },
    m(r, i) {
      t && t.m(r, i), L(r, e, i);
    },
    p(r, [i]) {
      r[0].visible
        ? t
          ? t.p(r, i)
          : ((t = ze(r)), t.c(), t.m(e.parentNode, e))
        : t && (t.d(1), (t = null));
    },
    i: _,
    o: _,
    d(r) {
      r && x(e), t && t.d(r);
    },
  };
}
function bn(n, e, t) {
  let r = { visible: !1, message: "" };
  return (
    Z("request", (i) => {
      t(0, (r.visible = i.visible), r), t(0, (r.message = i.message), r);
    }),
    [r]
  );
}
class Cn extends R {
  constructor(e) {
    super(), T(this, e, bn, _n, q, {});
  }
}
function $n(n) {
  let e,
    t,
    r,
    i,
    s,
    o,
    f,
    u,
    a,
    h,
    d,
    V,
    v,
    g,
    b,
    y,
    F,
    M,
    B,
    k,
    w,
    D,
    H,
    E,
    O,
    Y,
    U,
    J;
  return (
    (s = new qt({})),
    (f = new Cn({})),
    (a = new an({})),
    (d = new on({})),
    (v = new gn({})),
    (b = new rn({})),
    (M = new zt({})),
    (w = new Jt({})),
    (E = new Yt({})),
    (U = new Dt({})),
    {
      c() {
        (e = m("main")),
          (t = m("img")),
          (i = C()),
          X(s.$$.fragment),
          (o = C()),
          X(f.$$.fragment),
          (u = C()),
          X(a.$$.fragment),
          (h = C()),
          X(d.$$.fragment),
          (V = C()),
          X(v.$$.fragment),
          (g = C()),
          X(b.$$.fragment),
          (y = C()),
          (F = m("div")),
          X(M.$$.fragment),
          (B = C()),
          (k = m("div")),
          X(w.$$.fragment),
          (D = C()),
          (H = m("div")),
          X(E.$$.fragment),
          (Y = C()),
          X(U.$$.fragment),
          l(F, "class", "absolute left-[2.70rem] bottom-[18.38rem]"),
          l(k, "class", "absolute left-[6.70rem] bottom-[18.38rem]"),
          l(H, "class", "absolute left-[10.70rem] bottom-[18.38rem]"),
          l(e, "class", "h-screen relative overflow-hidden");
      },
      m(p, z) {
        L(p, e, z),
          c(e, t),
          c(e, i),
          A(s, e, null),
          c(e, o),
          A(f, e, null),
          c(e, u),
          A(a, e, null),
          c(e, h),
          A(d, e, null),
          c(e, V),
          A(v, e, null),
          c(e, g),
          A(b, e, null),
          c(e, y),
          c(e, F),
          A(M, F, null),
          c(e, B),
          c(e, k),
          A(w, k, null),
          c(e, D),
          c(e, H),
          A(E, H, null),
          L(p, Y, z),
          A(U, p, z),
          (J = !0);
      },
      p: _,
      i(p) {
        J ||
          (N(s.$$.fragment, p),
          N(f.$$.fragment, p),
          N(a.$$.fragment, p),
          N(d.$$.fragment, p),
          N(v.$$.fragment, p),
          N(b.$$.fragment, p),
          N(M.$$.fragment, p),
          N(w.$$.fragment, p),
          N(E.$$.fragment, p),
          p &&
            he(() => {
              J && (O || (O = qe(e, Ae, { duration: 150 }, !0)), O.run(1));
            }),
          N(U.$$.fragment, p),
          (J = !0));
      },
      o(p) {
        S(s.$$.fragment, p),
          S(f.$$.fragment, p),
          S(a.$$.fragment, p),
          S(d.$$.fragment, p),
          S(v.$$.fragment, p),
          S(b.$$.fragment, p),
          S(M.$$.fragment, p),
          S(w.$$.fragment, p),
          S(E.$$.fragment, p),
          p && (O || (O = qe(e, Ae, { duration: 150 }, !1)), O.run(0)),
          S(U.$$.fragment, p),
          (J = !1);
      },
      d(p) {
        p && (x(e), x(Y)),
          I(s),
          I(f),
          I(a),
          I(d),
          I(v),
          I(b),
          I(M),
          I(w),
          I(E),
          p && O && O.end(),
          I(U, p);
      },
    }
  );
}
class vn extends R {
  constructor(e) {
    super(), T(this, e, null, $n, q, {});
  }
}
const Ge = Me(!1);
function Ue(n) {
  let e;
  const t = n[2].default,
    r = at(t, n, n[1], null);
  return {
    c() {
      r && r.c();
    },
    m(i, s) {
      r && r.m(i, s), (e = !0);
    },
    p(i, s) {
      r &&
        r.p &&
        (!e || s & 2) &&
        dt(r, t, i, i[1], e ? ut(t, i[1], s, null) : mt(i[1]), null);
    },
    i(i) {
      e || (N(r, i), (e = !0));
    },
    o(i) {
      S(r, i), (e = !1);
    },
    d(i) {
      r && r.d(i);
    },
  };
}
function wn(n) {
  let e,
    t,
    r = n[0] && Ue(n);
  return {
    c() {
      r && r.c(), (e = we());
    },
    m(i, s) {
      r && r.m(i, s), L(i, e, s), (t = !0);
    },
    p(i, [s]) {
      i[0]
        ? r
          ? (r.p(i, s), s & 1 && N(r, 1))
          : ((r = Ue(i)), r.c(), N(r, 1), r.m(e.parentNode, e))
        : r &&
          (Nt(),
          S(r, 1, 1, () => {
            r = null;
          }),
          Et());
    },
    i(i) {
      t || (N(r), (t = !0));
    },
    o(i) {
      S(r), (t = !1);
    },
    d(i) {
      i && x(e), r && r.d(i);
    },
  };
}
function xn(n, e, t) {
  let r;
  He(n, Ge, (o) => t(0, (r = o)));
  let { $$slots: i = {}, $$scope: s } = e;
  return (
    Z("setVisible", Ge.set),
    (n.$$set = (o) => {
      "$$scope" in o && t(1, (s = o.$$scope));
    }),
    [r, s, i]
  );
}
class yn extends R {
  constructor(e) {
    super(), T(this, e, xn, wn, q, {});
  }
}
class kn {
  constructor(e, t) {
    ee(this, "events");
    ee(this, "timer", 1e3);
    (this.events = e), t && (this.timer = t), it() && this.startProcessing();
  }
  startProcessing() {
    this.events.forEach((e) => {
      setTimeout(() => {
        this.handleEvent(e);
      }, this.timer);
    });
  }
  handleEvent(e) {
    console.log("Processing event:", e),
      setTimeout(() => {
        window.dispatchEvent(new MessageEvent("message", { data: { ...e } }));
      });
  }
}
function Ln(n) {
  let e, t;
  return (
    (e = new vn({})),
    {
      c() {
        X(e.$$.fragment);
      },
      m(r, i) {
        A(e, r, i), (t = !0);
      },
      i(r) {
        t || (N(e.$$.fragment, r), (t = !0));
      },
      o(r) {
        S(e.$$.fragment, r), (t = !1);
      },
      d(r) {
        I(e, r);
      },
    }
  );
}
function Vn(n) {
  let e, t;
  return (
    (e = new yn({
      props: { $$slots: { default: [Ln] }, $$scope: { ctx: n } },
    })),
    {
      c() {
        X(e.$$.fragment);
      },
      m(r, i) {
        A(e, r, i), (t = !0);
      },
      p(r, [i]) {
        const s = {};
        i & 1 && (s.$$scope = { dirty: i, ctx: r }), e.$set(s);
      },
      i(r) {
        t || (N(e.$$.fragment, r), (t = !0));
      },
      o(r) {
        S(e.$$.fragment, r), (t = !1);
      },
      d(r) {
        I(e, r);
      },
    }
  );
}
function Hn(n) {
  return new kn([{ action: "setVisible", data: !0 }]), [];
}
class Fn extends R {
  constructor(e) {
    super(), T(this, e, Hn, Vn, q, {});
  }
}
new Fn({ target: document.getElementById("app") });
