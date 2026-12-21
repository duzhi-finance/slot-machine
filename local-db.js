// =====================================================================
//  光美 新春開運拉霸：iPad 本機紀錄
//  沒有設定雲端資料庫時，抽獎紀錄存在這台 iPad（或電腦）的瀏覽器裡。
//  抽獎頁和紀錄頁要在同一台裝置、同一個瀏覽器開，才看得到同一份紀錄。
// =====================================================================
(function(){
  const C = window.GM_CONFIG || {};
  const K = 'gm-local-db-' + (C.EVENT || '2027');
  const CH = 'ABCDEFGHJKLMNPQRSTUVWXYZ23456789';
  const load = () => { try { return JSON.parse(localStorage.getItem(K)) || {draws: []}; } catch(e){ return {draws: []}; } };
  const save = d => localStorage.setItem(K, JSON.stringify(d));
  const prizes = () => C.PRIZES || [];
  const given = (d, i) => d.draws.filter(x => x.prize === i).length;
  const left = (d, i) => { const p = prizes()[i]; return p.stock == null || given(d, i) < p.stock; };
  const phone = v => { const s = String(v || '').replace(/\D/g, '').replace(/^8869/, '09'); return /^09\d{8}$/.test(s) ? s : null; };
  const pinOk = p => !!C.STAFF_PIN && String(p) === String(C.STAFF_PIN);
  function out(x, full){
    const p = prizes()[x.prize] || {};
    const o = {lv: p.lv, title: p.title, note: p.note || '', sym: p.sym || p.icon || '囍', three: !!p.sym,
               name: x.name, at: x.at, redeemed_at: x.redeemed_at || null};
    if(full) Object.assign(o, {code: x.code, phone: x.phone, channel: x.channel});
    return o;
  }
  const fns = {
    prize_list(){
      const d = load();
      return {open: C.OPEN !== false, prizes: prizes().map((p, i) => ({lv: p.lv, title: p.title, note: p.note || '', sym: p.sym || null, icon: p.icon || null, sold_out: !left(d, i)}))};
    },
    draw(a){
      const ph = phone(a.p_phone), nm = String(a.p_name || '').trim().slice(0, 30);
      if(!ph) return {status: 'bad_phone'};
      if(!nm) return {status: 'bad_name'};
      const d = load();
      const had = d.draws.find(x => x.phone === ph);
      if(had) return {status: 'already', draw: out(had, false)};
      if(C.OPEN === false) return {status: 'closed'};
      const pool = prizes().map((p, i) => ({i, w: left(d, i) ? (p.w || 0) : 0})).filter(p => p.w > 0);
      const total = pool.reduce((s, p) => s + p.w, 0);
      if(!total) return {status: 'sold_out'};
      let r = Math.random() * total, pick = pool[pool.length - 1].i;
      for(const p of pool){ if((r -= p.w) < 0){ pick = p.i; break; } }
      let code;
      do { code = 'GM-' + Array.from({length: 6}, () => CH[Math.floor(Math.random() * CH.length)]).join(''); }
      while(d.draws.some(x => x.code === code));
      const x = {phone: ph, name: nm, prize: pick, code, channel: 'store', at: new Date().toISOString(), redeemed_at: null};
      d.draws.push(x); save(d);
      return {status: 'ok', draw: out(x, true)};
    },
    staff_stats(a){
      if(!pinOk(a.p_pin)) return {status: 'bad_pin'};
      const d = load();
      return {status: 'ok', open: C.OPEN !== false, total: d.draws.length, store: d.draws.length,
        prizes: prizes().map((p, i) => ({lv: p.lv, title: p.title, stock: p.stock == null ? null : p.stock, given: given(d, i),
          redeemed: d.draws.filter(x => x.prize === i && x.redeemed_at).length}))};
    },
    staff_find(a){
      if(!pinOk(a.p_pin)) return {status: 'bad_pin'};
      const q = String(a.p_q || '').trim().toLowerCase(), qd = q.replace(/\D/g, '');
      const rows = load().draws.filter(x => !q || x.code.toLowerCase().includes(q) || x.name.toLowerCase().includes(q) || (qd.length >= 3 && x.phone.includes(qd)))
        .sort((a, b) => b.at < a.at ? -1 : 1).slice(0, 50).map(x => out(x, true));
      return {status: 'ok', rows};
    },
    staff_redeem(a){
      if(!pinOk(a.p_pin)) return {status: 'bad_pin'};
      const d = load(), x = d.draws.find(x => x.code === String(a.p_code || '').trim().toUpperCase());
      if(!x) return {status: 'not_found'};
      if(a.p_undo) x.redeemed_at = null;
      else if(x.redeemed_at) return {status: 'already_redeemed', draw: out(x, true)};
      else x.redeemed_at = new Date().toISOString();
      save(d);
      return {status: 'ok', draw: out(x, true)};
    }
  };
  window.GM_LOCAL = {
    rpc: async (fn, a) => fns[fn](a || {}),
    csv(){
      const t = v => v ? new Date(v).toLocaleString('zh-TW') : '';
      const rows = [['抽獎時間', '姓名', '手機', '獎項', '獎品', '兌換碼', '兌換時間']].concat(
        load().draws.map(x => { const p = prizes()[x.prize] || {}; return [t(x.at), x.name, '="' + x.phone + '"', p.lv, p.title, x.code, t(x.redeemed_at)]; }));
      return '\ufeff' + rows.map(r => r.map(v => '"' + String(v ?? '').replace(/"/g, '""') + '"').join(',')).join('\r\n');
    },
    all: () => load().draws.slice().reverse().map(x => out(x, true)),
    clear(){ localStorage.removeItem(K); },
    count: () => load().draws.length
  };
})();
