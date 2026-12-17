// 9-16: 配線とピンの遅れつきのイベント駆動で、配置配線の済んだ回路の速いクロックの側を回す。
// 使い方: 16-ev-sim <網の表> <周期 ps> <クロック数> [--worst]
// 出力: 指紋 (16 進)、イベント数。--worst なら、毎クロック一番遅く変わった順序素子の入力の時刻も出す。
// 環境変数 TRACE=<ファイル> なら、初めの値 (init 網 値) と、網が変わるたびに (時刻ps 網 値) を書き出す。
#include <cstdio>
#include <cstdlib>
#include <cstring>
#include <cstdint>
#include <string>
#include <vector>
#include <sstream>
#include <fstream>
#include <iostream>
#include <algorithm>
using namespace std;
typedef long long ll;

struct Pin { int net; int delay; };
struct Comb { int out; int kind; ll arg; vector<Pin> in; vector<int> idx; };   // kind 0 lut 1 mux 2 buf 3 rsum 4 rcout 5 asum 6 acout
struct SeqPin { int net, delay, setup; };
struct FF { int type; int q; int init; int clk2q, async_d; vector<SeqPin> in; string name; };  // in[0]=D, then control
struct LRam { int dout[4]; uint16_t mem[4]; int clk2; vector<SeqPin> in; vector<Pin> rad; string name; };  // in: DI4 WAD4 WRE CE
struct Sp { int width, wmode, blk; vector<SeqPin> in; vector<int> dout, dly; vector<uint8_t> mem; string name; };

int NN;
vector<uint8_t> val;
vector<Comb> combs;
vector<FF> dffs;
vector<LRam> lrams;
vector<Sp> sps;
vector<vector<pair<int,int>>> fanout;     // 網 → (受け手, ピン)。受け手: 0..C-1 は節、C+ は順序素子のピン (遅れは別表)
vector<vector<int>> fan_delay;
vector<pair<int,ll>> forces;              // (網, クロック)
vector<int> sig, watch;
vector<uint8_t> pinv;                     // 受け手のピンの値 (節: ピンごと)
vector<int> pin_base;
int C;

// 時刻の輪。イベントは (時刻, 種類, 番号, 値)
struct Ev { int kind; int a; int b; uint8_t v; };   // kind 0: 網を値にする, 1: 節のピン (a 節, b ピン), 2: 順序のピン (a 通し番号)
const int RING = 1 << 18;
vector<vector<Ev>> ring(RING);
ll now = 0, nevents = 0, pending = 0;
#include <queue>
priority_queue<ll, vector<ll>, greater<ll>> times;
inline void push(ll t, Ev e) { auto& b = ring[t & (RING - 1)]; if (b.empty()) times.push(t); b.push_back(e); pending++; }

vector<uint8_t> seqv;        // 順序素子の入力ピンの今の値 (通し番号)
vector<ll> seq_changed;      // 最後に変わった時刻
vector<int> seq_setup;
vector<vector<int>> seq_of_net_dummy;
vector<int> seq_owner;       // 通し番号 → 素子 (符号で種類)

int eval(const Comb& c, const uint8_t* p) {
    switch (c.kind) {
    case 0: { int i = 0; for (size_t k = 0; k < c.idx.size(); k++) i |= p[k] << c.idx[k]; return (c.arg >> i) & 1; }
    case 1: return p[2] ? p[1] : p[0];
    case 2: return p[0];
    case 3: case 4: {
        int n = c.idx.size(), i = 0; for (int k = 0; k < n; k++) i |= p[k] << c.idx[k];
        int cin = c.in.size() > (size_t)n ? p[n] : 0;
        int s = (c.arg >> (4 | i)) & 1;
        if (c.kind == 3) return s ^ cin;
        return s ? cin : (int)((c.arg >> i) & 1); }
    case 5: case 6: {
        int s = p[2] ? (p[0] ^ p[1]) : (p[0] ^ !p[1]);
        if (c.kind == 5) return s ^ p[3];
        return s ? p[3] : p[0]; }
    }
    return 0;
}

int nseq = 0;
vector<vector<int>> net_to_seq;   // 網 → [(通し番号)] (遅れは seq_delay)
vector<int> seq_delay;

FILE* tr = nullptr;           // TRACE の書き出し先
void set_net(ll t, int n, uint8_t v) {
    if (val[n] == v) return;
    val[n] = v;
    if (tr) fprintf(tr, "%lld %d %d\n", t, n, v);
    for (size_t k = 0; k < fanout[n].size(); k++) {
        auto [node, pin] = fanout[n][k];
        push(t + fan_delay[n][k], Ev{1, node, pin, v});
    }
    for (int s : net_to_seq[n]) push(t + seq_delay[s], Ev{2, s, 0, v});
}

// 非同期のクリア・プリセット
vector<int> async_seq;   // 通し番号 → FF (非同期のピンなら)、無ければ -1

int main(int argc, char** argv) {
    if (argc < 4) { fprintf(stderr, "使い方: 16-ev-sim 網の表 周期ps クロック数 [--worst]\n"); return 2; }
    ll P = atoll(argv[2]), cycles = atoll(argv[3]);
    bool worst = argc > 4 && !strcmp(argv[4], "--worst");
    ifstream f(argv[1]); string line, w;
    getline(f, line); NN = atoi(line.c_str() + 5) + 16;
    vector<pair<int,int>> consts;
    vector<string> lines;
    while (getline(f, line)) lines.push_back(line);
    int maxnet = NN;
    auto parsepin = [&](const string& s, int& a, int& b) { sscanf(s.c_str(), "%d:%d", &a, &b); maxnet = max(maxnet, a + 1); };
    for (auto& L : lines) {
        istringstream is(L); is >> w;
        if (w == "comb") {
            Comb c; string kind; int n; is >> c.out >> kind >> c.arg >> n;
            c.kind = kind == "lut" ? 0 : kind == "mux" ? 1 : kind == "buf" ? 2 : kind == "rsum" ? 3 : kind == "rcout" ? 4 : kind == "asum" ? 5 : 6;
            for (int i = 0; i < n; i++) { string s; is >> s; Pin p; parsepin(s, p.net, p.delay); c.in.push_back(p); }
            int m; is >> m; for (int i = 0; i < m; i++) { int x; is >> x; c.idx.push_back(x); }
            maxnet = max(maxnet, c.out + 1); combs.push_back(c);
        } else if (w == "const") { int n, v; is >> n >> v; consts.push_back({n, v}); maxnet = max(maxnet, n + 1); }
        else if (w == "force") { int n, v; ll cyc; is >> n >> v >> cyc; consts.push_back({n, v}); forces.push_back({n, cyc}); }
        else if (w == "ff") {
            FF x; string t; int n; is >> t >> x.q >> x.init >> x.clk2q >> x.async_d >> n;
            static const char* T[] = {"DFF","DFFE","DFFR","DFFRE","DFFS","DFFSE","DFFC","DFFCE","DFFP","DFFPE"};
            x.type = -1; for (int i = 0; i < 10; i++) if (t == T[i]) x.type = i;
            for (int i = 0; i < n; i++) { string s; is >> s; char nm[16]; SeqPin p; sscanf(s.c_str(), "%15[^:]:%d:%d:%d", nm, &p.net, &p.delay, &p.setup); x.in.push_back(p); }
            is >> w >> x.name; dffs.push_back(x);
        } else if (w == "lram") {
            LRam r; for (int i = 0; i < 4; i++) is >> r.dout[i]; for (int i = 0; i < 4; i++) { ll v; is >> v; r.mem[i] = v; }
            int n; is >> r.clk2 >> n;
            for (int i = 0; i < n; i++) { string s; is >> s; SeqPin p; sscanf(s.c_str(), "%d:%d:%d", &p.net, &p.delay, &p.setup); r.in.push_back(p); }
            for (int i = 0; i < 16; i++) { string s; is >> s; Pin p; parsepin(s, p.net, p.delay); r.rad.push_back(p); }
            is >> w >> r.name; lrams.push_back(r);
        } else if (w == "sp") {
            Sp s; int n; is >> s.width >> s.wmode >> s.blk >> n;
            for (int i = 0; i < n; i++) { string x; is >> x; SeqPin p; sscanf(x.c_str(), "%d:%d:%d", &p.net, &p.delay, &p.setup); s.in.push_back(p); }
            for (int i = 0; i < s.width; i++) { int x; is >> x; s.dout.push_back(x); }
            for (int i = 0; i < s.width; i++) { int x; is >> x; s.dly.push_back(x); }
            string m; is >> m; for (char ch : m) s.mem.push_back(ch == '1');
            is >> w >> s.name; sps.push_back(s);
        } else if (w == "watch") { int n; is >> n; for (int i = 0; i < n; i++) { int x; is >> x; watch.push_back(x); } } else if (w == "sig") { int n; is >> n; for (int i = 0; i < n; i++) { int x; is >> x; sig.push_back(x); } }
    }
    NN = maxnet + 1;
    val.assign(NN, 0); fanout.assign(NN, {}); fan_delay.assign(NN, {}); net_to_seq.assign(NN, {});
    C = combs.size();
    // 節のピン
    pin_base.resize(C + 1); int tot = 0;
    for (int i = 0; i < C; i++) { pin_base[i] = tot; tot += combs[i].in.size(); }
    pinv.assign(tot, 0);
    for (int i = 0; i < C; i++) for (size_t k = 0; k < combs[i].in.size(); k++) { fanout[combs[i].in[k].net].push_back({i, (int)k}); fan_delay[combs[i].in[k].net].push_back(combs[i].in[k].delay); }
    // 分散 RAM の読み出しは、RAD を入力にする節として扱う (節の番号 C + r*4 + i)
    // 順序素子の入力ピンに通し番号を振る
    vector<int> ff_base(dffs.size()), lr_base(lrams.size()), sp_base(sps.size());
    auto addseq = [&](const SeqPin& p) { net_to_seq[p.net].push_back(nseq); seq_delay.push_back(p.delay); seq_setup.push_back(p.setup); return nseq++; };
    for (size_t i = 0; i < dffs.size(); i++) { ff_base[i] = nseq; for (auto& p : dffs[i].in) addseq(p); }
    for (size_t i = 0; i < lrams.size(); i++) { lr_base[i] = nseq; for (auto& p : lrams[i].in) addseq(p); }
    for (size_t i = 0; i < sps.size(); i++) { sp_base[i] = nseq; for (auto& p : sps[i].in) addseq(p); }
    async_seq.assign(nseq, -1);
    for (size_t i = 0; i < dffs.size(); i++) if (dffs[i].type >= 6) async_seq[ff_base[i] + dffs[i].in.size() - 1] = i;
    seqv.assign(nseq, 0); seq_changed.assign(nseq, -1);
    // 分散 RAM の読み出しの節 (RAD 4 本 → DO 1 本)
    int lr_node0 = C;
    vector<int> lr_pin_base;
    for (size_t r = 0; r < lrams.size(); r++) for (int i = 0; i < 4; i++) {
        lr_pin_base.push_back(pinv.size());
        for (int k = 0; k < 4; k++) { auto& p = lrams[r].rad[i * 4 + k]; fanout[p.net].push_back({lr_node0 + (int)(r * 4 + i), k}); fan_delay[p.net].push_back(p.delay); pinv.push_back(0); }
    }
    auto lr_eval = [&](int r, int i) { int a = 0; for (int k = 0; k < 4; k++) a |= pinv[lr_pin_base[r * 4 + i] + k] << k; return (lrams[r].mem[i] >> a) & 1; };
    // 初期値
    for (auto [n, v] : consts) val[n] = v;
    for (auto& x : dffs) val[x.q] = x.init;
    for (size_t r = 0; r < lrams.size(); r++) for (int i = 0; i < 4; i++) val[lrams[r].dout[i]] = lrams[r].mem[i] & 1;
    for (auto& s : sps) for (int d : s.dout) val[d] = 0;
    // 落ち着くまで回す
    bool loop_ok = false;
    for (int it = 0; it < 2000 && !loop_ok; it++) {
        loop_ok = true;
        for (int i = 0; i < C; i++) { uint8_t* p = &pinv[pin_base[i]]; for (size_t k = 0; k < combs[i].in.size(); k++) p[k] = val[combs[i].in[k].net]; int v = eval(combs[i], p); if (v != val[combs[i].out]) { val[combs[i].out] = v; loop_ok = false; } }
        for (size_t r = 0; r < lrams.size(); r++) for (int i = 0; i < 4; i++) { for (int k = 0; k < 4; k++) pinv[lr_pin_base[r * 4 + i] + k] = val[lrams[r].rad[i * 4 + k].net]; int v = lr_eval(r, i); if (v != val[lrams[r].dout[i]]) { val[lrams[r].dout[i]] = v; loop_ok = false; } }
    }
    if (!loop_ok) fprintf(stderr, "警告: 初めの状態が落ち着かない (輪がある?)\n");
    for (int s = 0; s < nseq; s++) seqv[s] = 0;
    for (size_t i = 0; i < dffs.size(); i++) for (size_t k = 0; k < dffs[i].in.size(); k++) seqv[ff_base[i] + k] = val[dffs[i].in[k].net];
    for (size_t i = 0; i < lrams.size(); i++) for (size_t k = 0; k < lrams[i].in.size(); k++) seqv[lr_base[i] + k] = val[lrams[i].in[k].net];
    for (size_t i = 0; i < sps.size(); i++) for (size_t k = 0; k < sps[i].in.size(); k++) seqv[sp_base[i] + k] = val[sps[i].in[k].net];

    // セットアップの値ごとに、取り込む時刻を分ける
    vector<int> setups(seq_setup); sort(setups.begin(), setups.end()); setups.erase(unique(setups.begin(), setups.end()), setups.end());
    vector<vector<int>> by_setup(setups.size());
    for (int s = 0; s < nseq; s++) by_setup[lower_bound(setups.begin(), setups.end(), seq_setup[s]) - setups.begin()].push_back(s);
    if (getenv("TRACE")) { tr = fopen(getenv("TRACE"), "w"); for (int n = 0; n < NN; n++) fprintf(tr, "init %d %d\n", n, val[n]); }
    vector<uint8_t> sampled(nseq);
    ll worst_late = 0; string worst_name; ll worst_cycle = -1;
    vector<uint8_t> touched(C + lrams.size() * 4, 0); vector<int> tlist;
    auto process_slot = [&](ll t) {
        auto& b = ring[t & (RING - 1)];
        for (size_t k = 0; k < b.size(); k++) {   // 同じ時刻に足されたイベントも拾う
            Ev e = b[k]; nevents++; pending--;
            if (e.kind == 0) set_net(t, e.a, e.v);
            else if (e.kind == 1) {
                if (e.a < C) pinv[pin_base[e.a] + e.b] = e.v; else pinv[lr_pin_base[e.a - C] + e.b] = e.v;
                if (!touched[e.a]) { touched[e.a] = 1; tlist.push_back(e.a); }
                if (k + 1 == b.size()) {
                    for (int n : tlist) { touched[n] = 0; int v, out;
                        if (n < C) { v = eval(combs[n], &pinv[pin_base[n]]); out = combs[n].out; }
                        else { int r = (n - C) / 4, i = (n - C) % 4; v = lr_eval(r, i); out = lrams[r].dout[i]; }
                        set_net(t, out, v); }
                    tlist.clear();
                }
            } else {
                if (seqv[e.a] != e.v) { seqv[e.a] = e.v; seq_changed[e.a] = t; }
                int fi = async_seq[e.a];
                if (fi >= 0 && e.v) { auto& x = dffs[fi]; push(t + x.async_d, Ev{0, x.q, 0, (uint8_t)(x.type >= 8)}); }
            }
            if (k + 1 == b.size() && !tlist.empty()) {   // 最後が順序のピンだったとき
                for (int n : tlist) { touched[n] = 0; int v, out;
                    if (n < C) { v = eval(combs[n], &pinv[pin_base[n]]); out = combs[n].out; }
                    else { int r = (n - C) / 4, i = (n - C) % 4; v = lr_eval(r, i); out = lrams[r].dout[i]; }
                    set_net(t, out, v); }
                tlist.clear();
            }
        }
        b.clear();
    };
    ll edge_prev = 0;
    for (ll k = 1; k <= cycles; k++) {
        ll E = k * P;
        // 取り込む時刻まで進める
        for (size_t g = setups.size(); g-- > 0;) {
            ll ts = E - setups[g];
            while (!times.empty() && times.top() <= ts) { ll t = times.top(); times.pop(); process_slot(t); }
            for (int s : by_setup[g]) sampled[s] = seqv[s];
        }
        while (!times.empty() && times.top() <= E) { ll t = times.top(); times.pop(); process_slot(t); }
        if (worst) {   // 前の端から、取り込まれた入力が最後に変わった時刻まで
            for (int s = 0; s < nseq; s++) if (seq_changed[s] > edge_prev) { ll late = seq_changed[s] - edge_prev + seq_setup[s];
                if (late > worst_late) { worst_late = late; worst_cycle = k; int o = s; string nm = "?";
                    for (size_t i = 0; i < dffs.size(); i++) if (o >= ff_base[i] && o < ff_base[i] + (int)dffs[i].in.size()) nm = dffs[i].name + "/" + to_string(o - ff_base[i]);
                    for (size_t i = 0; i < lrams.size(); i++) if (o >= lr_base[i] && o < lr_base[i] + (int)lrams[i].in.size()) nm = lrams[i].name;
                    for (size_t i = 0; i < sps.size(); i++) if (o >= sp_base[i] && o < sp_base[i] + (int)sps[i].in.size()) nm = sps[i].name + "/" + to_string(o - sp_base[i]);
                    worst_name = nm; } }
        }
        if (!watch.empty() && getenv("WATCH")) { unsigned long long v = 0; for (size_t i = 0; i < watch.size(); i++) v |= (unsigned long long)val[watch[i]] << i; printf("%lld %08llx\n", k, v); }
        edge_prev = E;
        // 端: FF
        for (size_t i = 0; i < dffs.size(); i++) {
            auto& x = dffs[i]; const uint8_t* s = &sampled[ff_base[i]];
            int q = val[x.q], d = s[0], n = q;
            switch (x.type) {
            case 0: n = d; break; case 1: n = s[1] ? d : q; break;
            case 2: n = s[1] ? 0 : d; break; case 3: n = s[2] ? 0 : (s[1] ? d : q); break;
            case 4: n = s[1] ? 1 : d; break; case 5: n = s[2] ? 1 : (s[1] ? d : q); break;
            case 6: n = seqv[ff_base[i] + 1] ? 0 : d; break; case 7: n = seqv[ff_base[i] + 2] ? 0 : (s[1] ? d : q); break;
            case 8: n = seqv[ff_base[i] + 1] ? 1 : d; break; case 9: n = seqv[ff_base[i] + 2] ? 1 : (s[1] ? d : q); break;
            }
            if (n != q) push(E + x.clk2q, Ev{0, x.q, 0, (uint8_t)n});
        }
        // 分散 RAM: DI0-3 WAD0-3 WRE CE
        for (size_t r = 0; r < lrams.size(); r++) {
            auto& m = lrams[r]; const uint8_t* s = &sampled[lr_base[r]];
            if (s[8] && s[9]) { int a = s[4] | s[5] << 1 | s[6] << 2 | s[7] << 3;
                for (int i = 0; i < 4; i++) { m.mem[i] = (m.mem[i] & ~(1 << a)) | (s[i] << a); }
                // 書いた後の読み出しは CLK→DO の遅れで: 節を時刻に積む代わりに、RAD のピンに同じ値のイベントを入れる
                for (int i = 0; i < 4; i++) push(E + m.clk2, Ev{1, C + (int)r * 4 + i, 0, pinv[lr_pin_base[r * 4 + i]]});
            }
        }
        // ブロック RAM: CE WRE AD0-13 DI* BLKSEL0-2
        for (size_t r = 0; r < sps.size(); r++) {
            auto& m = sps[r]; const uint8_t* s = &sampled[sp_base[r]];
            int W = m.width, blk = s[2 + 14 + W] | s[3 + 14 + W] << 1 | s[4 + 14 + W] << 2;
            if (!s[0] || blk != m.blk) continue;
            int ad = 0; for (int i = 0; i < 14; i++) ad |= s[2 + i] << i;
            int word = W == 9 ? ad >> 3 : ad >> 4;
            vector<uint8_t> old(m.mem.begin() + word * W, m.mem.begin() + word * W + W);
            if (s[1]) {
                for (int b = 0; b < W; b++) { bool en = W == 9 ? true : ((b < 9) ? (ad & 1) : (ad & 2)); if (en) m.mem[word * W + b] = s[2 + 14 + b]; }
            }
            const uint8_t* outv = (s[1] && m.wmode == 0) ? nullptr : (s[1] && m.wmode == 1 ? &m.mem[word * W] : old.data());
            if (outv) for (int b = 0; b < W; b++) push(E + m.dly[b], Ev{0, m.dout[b], 0, outv[b]});
        }
        for (auto [n, cyc] : forces) if (k == cyc) push(E + 1, Ev{0, n, 0, 1});
    }
    if (tr) fclose(tr);
    // 指紋
    unsigned long long sv = 0; for (size_t i = 0; i < sig.size(); i++) sv |= (unsigned long long)val[sig[i]] << i;
    printf("sig %08llx events %lld", sv, nevents);
    if (worst) printf(" worst %lld ps cycle %lld at %s", worst_late, worst_cycle, worst_name.c_str());
    printf("\n");
}
