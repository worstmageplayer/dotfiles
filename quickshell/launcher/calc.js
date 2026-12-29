.pragma library

function snapZero(v) {
    return Math.abs(v) < 1e-15 ? 0 : v;
}

const CONSTS = Object.assign(Object.create(null), {
    pi: Math.PI,
    e: Math.E,
    tau: Math.PI * 2
});

const FUNCS = Object.assign(Object.create(null), {
    sqrt: [Math.sqrt, 1, 1],
    abs: [Math.abs, 1, 1],
    sin: [x => snapZero(Math.sin(x)), 1, 1],
    cos: [x => snapZero(Math.cos(x)), 1, 1],
    tan: [x => snapZero(Math.tan(x)), 1, 1],
    asin: [Math.asin, 1, 1],
    acos: [Math.acos, 1, 1],
    atan: [Math.atan, 1, 1],
    ln: [Math.log, 1, 1],
    log: [Math.log10, 1, 1],
    log2: [Math.log2, 1, 1],
    exp: [Math.exp, 1, 1],
    floor: [Math.floor, 1, 1],
    ceil: [Math.ceil, 1, 1],
    round: [Math.round, 1, 1],
    min: [Math.min, 1, Infinity],
    max: [Math.max, 1, Infinity],
    pow: [Math.pow, 2, 2]
});

function tokenize(src) {
    const tokens = [];
    let i = 0;
    const len = src.length;
    while (i < len) {
        const ch = src[i];
        if (ch === " " || ch === "\t") {
            i++;
            continue;
        }
        if (ch === "0" && (src[i + 1] === "x" || src[i + 1] === "X")) {
            let j = i + 2;
            while (j < len && /[0-9a-fA-F_]/.test(src[j]))
                j++;
            const raw = src.slice(i + 2, j).replace(/_/g, "");
            if (!raw.length)
                return null;
            tokens.push({ t: "num", v: parseInt(raw, 16) });
            i = j;
            continue;
        }
        if ((ch >= "0" && ch <= "9") || (ch === "." && i + 1 < len && src[i + 1] >= "0" && src[i + 1] <= "9")) {
            let j = i;
            let seenDot = false;
            while (j < len && ((src[j] >= "0" && src[j] <= "9") || src[j] === "_" || (src[j] === "." && !seenDot))) {
                if (src[j] === ".")
                    seenDot = true;
                j++;
            }
            if (j < len && (src[j] === "e" || src[j] === "E")) {
                let k = j + 1;
                if (k < len && (src[k] === "+" || src[k] === "-"))
                    k++;
                const expStart = k;
                while (k < len && src[k] >= "0" && src[k] <= "9")
                    k++;
                if (k > expStart)
                    j = k;
            }
            const val = Number(src.slice(i, j).replace(/_/g, ""));
            if (!isFinite(val))
                return null;
            tokens.push({ t: "num", v: val });
            i = j;
            continue;
        }
        if ((ch >= "a" && ch <= "z") || (ch >= "A" && ch <= "Z")) {
            let j = i;
            while (j < len && /[a-zA-Z0-9]/.test(src[j]))
                j++;
            tokens.push({ t: "id", v: src.slice(i, j).toLowerCase() });
            i = j;
            continue;
        }
        if (ch === "*" && src[i + 1] === "*") {
            tokens.push({ t: "op", v: "^" });
            i += 2;
            continue;
        }
        if ("+-*/%^(),".includes(ch)) {
            tokens.push({ t: ch === "(" || ch === ")" || ch === "," ? ch : "op", v: ch });
            i++;
            continue;
        }
        return null;
    }
    return tokens;
}

function formatNumber(n) {
    if (!isFinite(n))
        return null;
    if (Object.is(n, -0) || n === 0)
        return "0";
    if (Number.isSafeInteger(n))
        return n.toString();
    if (Math.abs(n) >= 1e15 || Math.abs(n) < 1e-6)
        return Number(n.toPrecision(10)).toString();
    return Number(n.toPrecision(12)).toString();
}

function evaluate(query) {
    const trimmed = query.trim();
    if (!trimmed.length)
        return null;

    const forced = trimmed.startsWith("=");
    const expr = forced ? trimmed.slice(1).trim() : trimmed;
    if (!expr.length)
        return null;

    if (!forced && !/[+\-*/%^()]|^0[xX]/.test(expr))
        return null;

    const tokens = tokenize(expr);
    if (!tokens || !tokens.length)
        return null;

    let pos = 0;
    function peek() {
        return tokens[pos];
    }
    function next() {
        return tokens[pos++];
    }

    function parseExpr() {
        let left = parseTerm();
        while (peek() && peek().t === "op" && (peek().v === "+" || peek().v === "-")) {
            const op = next().v;
            const right = parseTerm();
            left = op === "+" ? left + right : left - right;
        }
        return left;
    }

    function parseTerm() {
        let left = parseUnary();
        while (peek() && peek().t === "op" && (peek().v === "*" || peek().v === "/" || peek().v === "%")) {
            const op = next().v;
            const right = parseUnary();
            if (op === "*")
                left *= right;
            else if (op === "/")
                left /= right;
            else
                left %= right;
        }
        return left;
    }

    function parseUnary() {
        if (peek() && peek().t === "op" && (peek().v === "+" || peek().v === "-")) {
            const op = next().v;
            const v = parseUnary();
            return op === "-" ? -v : v;
        }
        return parsePower();
    }

    function parsePower() {
        let base = parsePrimary();
        if (peek() && peek().t === "op" && peek().v === "^") {
            next();
            const exp = parseUnary();
            base = Math.pow(base, exp);
        }
        return base;
    }

    function parsePrimary() {
        const tok = peek();
        if (!tok)
            throw new Error("eof");
        if (tok.t === "num") {
            next();
            return tok.v;
        }
        if (tok.t === "id") {
            next();
            if (peek() && peek().t === "(") {
                const spec = FUNCS[tok.v];
                if (!spec)
                    throw new Error("fn");
                next(); // '('
                const args = [];
                if (peek() && peek().t !== ")") {
                    args.push(parseExpr());
                    while (peek() && peek().t === ",") {
                        next();
                        args.push(parseExpr());
                    }
                }
                if (!peek() || peek().t !== ")" || args.length < spec[1] || args.length > spec[2])
                    throw new Error("args");
                next(); // ')'
                return spec[0].apply(null, args);
            }
            if (tok.v in CONSTS)
                return CONSTS[tok.v];
            throw new Error("id");
        }
        if (tok.t === "(") {
            next();
            const v = parseExpr();
            if (!peek() || peek().t !== ")")
                throw new Error("paren");
            next();
            return v;
        }
        throw new Error("tok");
    }

    try {
        const val = parseExpr();
        if (pos !== tokens.length)
            return null;
        return formatNumber(val);
    } catch (e) {
        return null;
    }
}
