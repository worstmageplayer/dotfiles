.pragma library

function score(name, qs) {
    const chars = Array.from(name);
    const n = Array.from(name.toLowerCase());
    const ql = Array.from(qs.toLowerCase());
    let pos = [];
    let i = 0;
    for (const ch of ql) {
        i = n.indexOf(ch, i);
        if (i < 0)
            return null;
        pos.push(i++);
    }
    let j = pos[pos.length - 1];
    const bp = [];
    for (let k = ql.length - 1; k >= 0; k--) {
        j = n.lastIndexOf(ql[k], j);
        bp.unshift(j--);
    }
    pos = bp;
    let s = 0;
    pos.forEach((p, k) => {
        s += 16;
        const pc = chars[p - 1];
        if (p === 0)
            s += 14;
        else if (" -_.".includes(pc) || (chars[p] >= "A" && chars[p] <= "Z" && pc >= "a" && pc <= "z"))
            s += 9;
        if (k && pos[k - 1] === p - 1)
            s += 11;
        else if (k)
            s -= Math.min(p - pos[k - 1] - 1, 6);
    });
    s -= pos[0] * 0.6;
    return { s: s, pos: pos };
}

function search(apps, query, boost) {
    const q = query.replace(/\s+/g, "");
    if (!q.length)
        return [];
    const out = [];
    for (const a of apps) {
        const r = score(a.name, q);
        if (r)
            out.push({ entry: a.entry, id: a.id, name: a.name, pos: r.pos, s: r.s + boost(a.id) });
    }
    return out.sort((a, b) => b.s - a.s || a.name.length - b.name.length);
}

function escapeHtml(t) {
    return t.replace(/[&<>"']/g, c => ({ "&": "&amp;", "<": "&lt;", ">": "&gt;", "\"": "&quot;", "'": "&#39;" })[c]);
}

function highlight(name, pos, hov) {
    let out = "";
    const chars = Array.from(name);
    for (let k = 0; k < chars.length; k++) {
        const c = escapeHtml(chars[k]);
        out += pos.includes(k) ? `<b><font color="${hov}">${c}</font></b>` : c;
    }
    return out;
}
