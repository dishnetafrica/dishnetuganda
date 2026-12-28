# keepcheck109.py — the whole-text checks of the 5.18.109 derivation (root docs/81 §R.6; root docs/76 §T.8's rule,
# carried): K1–K7 with K4b, K5b and K5c over the result, every failure reported together, each rule with weakened copies
# refused for its own reason alone, then folder_check and its weakened copies. derive109.py calls run(doc, ctx) after
# partZ; nothing here edits the result — a weakened copy is a string, judged and dropped. Carried from
# wip/derive-5.18.108/keepcheck108.py (wip/derive-5.18.109/MAP.md, "keepcheck108.py" and "partZ and keepcheck109";
# CRITIC.md §1 RD29, RD36, RD39, RVS-15 and §3; HANDOFF.md "For partZ and keepcheck109"): the tokenizer and the display
# text below, K2, K4 and K7 unchanged in their code (a few comments rewrapped to 120 columns); the rest re-pointed to
# 5.18.109 — 5.18.108 the live release and the rollback's target, the pin the release. Every constant the parts hand
# over is read from ctx, never typed again here. 5.18.109's own (root docs/81 §R.6.3; §R.6.5 where they differ):
#   K1   the act clause covers thirteen keys (RD29): the five switches 5.18.108 kept, Parts E, V and U's three, Part E's
#        four settings and ai_plan_exclude_ids — the eight new keys read off the two releases' set_config; owner_cmds'
#        lines naming them are display text; SC-CA1's one run site is the one closed exception, its keys a closed set
#   K3   V1's line as partR writes it for 5.18.109, Parts E, V and U named
#   K4b  093's first apply revived (RD5, RD27): lk_rows_judge's one-row branch for MIG109_SC where lk_mg_g1 reads 093
#        absent; lk_mg_g1 by mode; MG_G1 in the state file; db_judge's sixth word and db_mig109; R7's and RB's calls
#   K5   the twenty display variables (ctx["dv109"]), each in one of five known forms built here and equal to partDV's;
#        every one naming set_config carries RD36's filter right before its $(LOGW …); none empty (RD29); rb_var called
#        only inside display text; SC-CA1's run a third known writer; the seed tool and the wording script never run
#   K5b  no product name, plan name or amount anywhere in the text (RD24; the header's log rule), each read off Git —
#        the pin's catalogue and the design records — never typed; O15's ids only where ctx["o15_ids"] puts them (RD38)
#   K5c  RD19's, RD39's and RVS-15's texts never in printed text; RD23's header texts nowhere
#   K6   the modes running a MigrationRunner are trial, neg and neg093 (RD5); Parts E, V, U, FW and O15's modes run
#        none, construct no CrmApiClient and open no book read-write
#
# Display text (root docs/76 §T.8, root docs/75 §L.1), defined once for K1 and K5 by a shell tokenizer, per command
# rather than per line:
#   - the arguments of echo, ok, bad, note, stop and hdr;
#   - a printf's arguments, unless it is printf -v, piped into a command other than tee, or writing into >( … );
#   - the right-hand side of each named display variable (DISPLAY_VARS, the same list as partDV's) when its
#     assignment is the whole command.
# A command substitution inside display text is code again, except for display commands inside it (arithmetic
# expansions included, review 4); a command substitution inside code is code whatever it holds. Output that leaves the
# terminal is code: a pipe, a process substitution, standard output to a file spaced or glued, standard error to a file
# beside >&2 — and the same after a group's closer, decided at the end of that command (reviews 3 and 4). Heredoc bodies
# (H) and single-quoted text (Q) are code; comments (# at a word's start) are neither. A whole line is skipped only as
# a PHP comment: # or // first, in the body of a heredoc delimited PHP — quoted, read by cat — the line wholly H, and no
# ?> on it (reviews 4 and 5). Each command's program is resolved (prefix words, leading redirections, docker exec and
# dxo followed), and a shell program is judged by what it is given: a literal -c string, or standard input (review 5).
import json
import re
import sys
import os

# derive109.py imports this file by name; a run that executes its text has no __file__, and its working directory is
# then this folder — either way wip/derive-5.18.109, whose partDV holds 5.18.109's display variables, never 5.18.108's
HERE = os.path.dirname(os.path.abspath(globals().get("__file__") or os.path.join(os.getcwd(), "keepcheck109.py")))
if HERE not in sys.path:
    sys.path.insert(0, HERE)
from d109lib import folder_check, git, md5_at
import partDV

if os.path.dirname(os.path.abspath(partDV.__file__)) != HERE or os.path.basename(HERE) != "derive-5.18.109":
    raise SystemExit("KEEP CHECK: partDV is not wip/derive-5.18.109's — the display variables are 5.18.109's alone")

DISPLAY_VARS = []   # ctx["dv109"]["vars"], filled by _configure before any text is read (the tokenizer reads it)
CFG = {}            # what the parts hand over and what Git gives, read once by _configure(ctx)
DISPLAY_WORDS = {"echo", "ok", "bad", "note", "stop", "hdr"}
KEYWORDS = {"!", "if", "then", "else", "elif", "do", "while", "until", "{", "}", "time", "fi", "done", "esac", "in"}
ASSIGN = re.compile(r"[A-Za-z_][A-Za-z0-9_]*(\[[^\]]*\])?\+?=")
_WORDRUN = re.compile(r"[^ \t\n;&|()<>'\"`$\\]+")
_DQRUN = re.compile(r'[^"\\$`]+')
_BRRUN = re.compile(r"[^}'\"\\$`]+")
V1_TEXT = "ROLLING BACK — the public address must never redirect"
NA_REFUSAL = ("if (!preg_match('#^/tmp/dnb-[0-9.]+-cih-[0-9]{8}T[0-9]{6}Z-[0-9]+/qf-[a-z0-9]+-[0-9]+$#', $dir) "
              "|| realpath($dir) !== $dir || !is_file($dir . '/plugin.sqlite3')) { echo '?notmp'; exit(2); }")


class ParseError(Exception):
    pass


class _Word:
    # redir_out: standard output to a file; err_file: standard error to a file (not /dev/null, not &N); to_err: >&2
    # (review 4)
    # stdin_in: standard input from <, << or <<<; psub_in: a <( … ) argument (review 5)
    __slots__ = ("s", "e", "subs", "psub_out", "redir_out", "err_file", "to_err", "stdin_in", "psub_in")

    def __init__(self, s):
        self.s, self.e, self.subs, self.psub_out, self.redir_out = s, s, [], False, False
        self.err_file = self.to_err = self.stdin_in = self.psub_in = False

    def out(self):
        """this word sends output somewhere other than the terminal"""
        return self.redir_out or self.psub_out or self.err_file


PREFIX_WORDS = {"command", "builtin", "exec", "nohup", "env"}   # a command word that runs the word after it (review 4)
SHELLS = {"sh", "bash", "dash", "zsh"}
REDIR_TOK = re.compile(r"(?:\d*|&|\{\w+\})(?:<<<|<<-?|<>|<&|<|>>|>\||>&|>|&>>|&>)")   # a redirection word (review 5)
DOCKER_ARG_OPTS = {"-u", "-e", "-w", "--user", "--env", "--workdir", "--env-file"}   # docker exec options with a value


class Tok:
    """One pass over the script: mask[i] is 'C' (code), 'D' (display text) or 'X' (comment)."""

    def __init__(self, t, display_vars):
        self.t, self.n, self.dv = t, len(t), set(display_vars)
        self.mask = bytearray(b"C" * self.n)
        self.pending = []   # heredocs waiting for the next newline at command level: (delimiter, strip_tabs)
        self.php_lines = set()   # the offsets of body lines of heredocs delimited PHP (review 4)
        self.cmdwords = []   # (offset, command word, effective command word), quotes and backslashes removed (review 4)
        end, spans = self.cmds(0, None)
        if self.pending:
            raise ParseError("a heredoc never ends")
        for s, e in spans:
            self.mask[s:e] = b"D" * (e - s)

    # ── command level ──
    def cmds(self, i, closer, array=False):
        t, n = self.t, self.n
        words, spans = [], []
        # grp: len(spans) at each open group (review 3); closed: the group whose closer this command follows; pat: a
        # case pattern is being read, where keywords are words (review 4); pin: this command reads the last one's pipe
        # (review 5)
        st = {"ci": None, "case": 0, "paren": 0, "grp": [], "spans": spans, "closed": None, "pat": False, "pin": False}

        def finish(piped_at=None):
            pin = st["pin"]
            if words or piped_at is not None:
                st["pin"] = piped_at is not None
            if words and not array:   # (review 5) an array's contents are words: never commands, never display text
                if st["ci"] is not None:
                    self.record(words, st["ci"], pin)
                spans.extend(self.judge(words, st["ci"], piped_at))
            for h in self.pending:   # a heredoc on a command with no command word belongs to no program
                if h[3] is None:
                    h[3] = ""
            # (review 4) a group's output is decided at the end of the command after its closer: a pipe, or a
            # redirection there of standard output or standard error to a file, makes the display text inside it code;
            # >&2 alone leaves it on the terminal (review 5)
            at, st["closed"] = st["closed"], None
            if at is not None and (piped_at is not None or any(w.out() for w in words)):
                del spans[at:]
            words.clear()
            st["ci"] = None

        def balanced(where):
            if st["grp"] or st["paren"]:   # (review 5) a group left open is a misreading, never a pass
                raise ParseError(f"a group is still open at {where} (offset {i})")

        while True:
            if i >= n:
                if closer is not None:
                    raise ParseError(f"unclosed {closer!r} opened before offset {i}")
                finish()
                balanced("the end of the text")
                return i, spans
            c = t[i]
            if c in " \t":
                i += 1
            elif c == "\\" and t.startswith("\\\n", i):
                i += 2
            elif c == "\n":
                finish()
                i += 1
                if self.pending:
                    i = self.bodies(i)
            elif c == "#":
                j = t.find("\n", i)
                j = n if j < 0 else j
                self.mask[i:j] = b"X" * (j - i)
                i = j
            elif c == ";":
                finish()
                k = 3 if t.startswith(";;&", i) else 2 if t.startswith((";;", ";&"), i) else 1
                if k > 1 and st["case"] > 0:
                    st["pat"] = True   # the next case pattern
                i += k
            elif c == "&" and not t.startswith("&>", i):
                finish()
                i += 2 if t.startswith("&&", i) else 1
            elif c == "|" and st["pat"]:
                i += 1   # (review 5) a case pattern's alternatives: no pipe
            elif c == "|":
                if t.startswith("||", i):
                    finish()
                    i += 2
                else:
                    finish(piped_at=i + (2 if t.startswith("|&", i) else 1))
                    i += 2 if t.startswith("|&", i) else 1
            elif c == "(" and st["pat"] and not words:
                i += 1   # a case pattern's optional opening parenthesis
            elif c == "(":
                if t.startswith("((", i):
                    w = _Word(i)
                    w.e = self.arith(i + 2, w)
                    self.add_word(words, w, st)
                    i = w.e
                else:
                    finish()
                    st["paren"] += 1
                    st["grp"].append(len(spans))
                    i += 1
            elif c == ")":
                if st["pat"] and st["case"] > 0:
                    finish()
                    st["pat"] = False   # a case pattern ends
                    i += 1
                elif st["paren"] > 0:
                    finish()
                    st["paren"] -= 1
                    self.group_end(i + 1, st)
                    i += 1
                elif st["case"] > 0:
                    finish()
                    i += 1
                elif closer == ")":
                    finish()
                    balanced("a closing parenthesis")
                    return i + 1, spans
                else:
                    raise ParseError(f"a stray ')' at offset {i}")
            elif c == "`" and closer == "`":
                finish()
                balanced("a closing backtick")
                return i + 1, spans
            else:
                w = self.word(i)
                self.add_word(words, w, st)
                i = w.e

    def add_word(self, words, w, st):
        words.append(w)
        txt = self.t[w.s:w.e]
        if st["pat"]:   # (review 4) inside a case pattern keywords are words; esac there ends the case
            if txt == "esac" and len(words) == 1:
                st["pat"] = False
                self.group_end(w.e, st)
                st["case"] = max(0, st["case"] - 1)
            return
        if st["ci"] is not None:
            cw = self.t[words[st["ci"]].s:words[st["ci"]].e]
            if cw == "case" and txt == "in" and len(words) == st["ci"] + 3:
                st["pat"] = True
                words.clear()   # (review 5) the header is done: a pattern's ( on this line is the pattern's
                st["ci"] = None
            elif cw in ("function", "coproc") and txt == "{":   # (review 4) a body opens: a group, a fresh command
                st["grp"].append(len(st["spans"]))
                words.clear()
                st["ci"] = None
            return
        if st["ci"] is None:
            if txt in ("{", "if", "for", "while", "until", "select", "then", "do", "else", "elif"):
                st["closed"] = None   # (review 5) a body opens: a closer just before it (f(), if ( … )) decides nothing
            if txt in ("{", "if", "for", "while", "until", "select"):
                st["grp"].append(len(st["spans"]))
            elif txt in ("}", "fi", "done", "esac"):
                self.group_end(w.e, st)
            if txt == "esac":
                st["case"] = max(0, st["case"] - 1)
            elif txt in KEYWORDS or ASSIGN.match(txt):
                pass
            else:
                st["ci"] = len(words) - 1
                if txt == "case":
                    st["case"] += 1
                    st["grp"].append(len(st["spans"]))

    def group_end(self, pos, st):
        """a group closes (review 3); finish() decides, at the end of the command its closer begins, whether its output
        goes to a pipe or a file (review 4)"""
        if st["grp"]:
            st["closed"] = st["grp"].pop()

    @staticmethod
    def unquote(x):
        """a word as the shell reads it, near enough: $'…' decoded, $ before a quote dropped, quotes and backslashes removed"""
        m = re.fullmatch(r"\$'((?:[^'\\]|\\.)*)'", x)
        if m:
            try:
                return m.group(1).encode("latin-1", "backslashreplace").decode("unicode_escape")
            except UnicodeDecodeError:
                pass
        return re.sub(r"[\"'\\]", "", re.sub(r"\$(?=['\"])", "", x))

    def record(self, words, ci, pin):
        """(reviews 4 and 5) the command word, the word it runs after command, builtin, exec, nohup, env or time -p, and
        the program a runner (docker exec, dxo) starts — read unquoted, leading redirections passed over — and what a
        shell program is given: a literal -c string, read for sourcing; standard input, a pipe or <( … ), refused"""
        raw = [self.t[w.s:w.e] for w in words[ci:]]
        bare = [self.unquote(x) for x in raw]
        L = len(bare)

        def past_redirections(k):
            while k < L:
                m = REDIR_TOK.match(raw[k])
                if not m:
                    break
                k += 2 if m.end() == len(raw[k]) else 1   # a bare operator's target is the next word
            return k

        k = past_redirections(0)
        while k < L - 1 and bare[k].startswith("-"):   # time -p: the keyword's own option
            k += 1
        chain, query = [], False
        while k < L - 1 and bare[k] in PREFIX_WORDS and not query:
            chain.append(bare[k])
            k = past_redirections(k + 1)
            while k < L - 1 and (bare[k].startswith("-") or ASSIGN.match(bare[k])):
                if chain[-1] == "command" and bare[k] in ("-v", "-V"):
                    query = True   # command -v NAME asks; it runs nothing
                k = past_redirections(k + 1)
        k = min(k, L - 1)
        eff = "command -v" if query else bare[k]
        p = k
        if eff == "docker" and p + 1 < L and bare[p + 1] == "exec":
            j = p + 2
            while j < L and bare[j].startswith("-"):
                j += 2 if bare[j] in DOCKER_ARG_OPTS else 1
            p = j + 1   # past the container
        elif eff == "dxo":   # the script's own docker exec, as the database's owner
            p += 1
        prog = os.path.basename(bare[p]) if p < L and not query else ""
        hits = []
        if prog in SHELLS:
            j, has_c, has_n = p + 1, False, False
            while j < L and len(bare[j]) > 1 and bare[j][0] in "-+":
                if bare[j] == "--":
                    j += 1
                    break
                if bare[j] in ("-o", "+o", "-O", "+O"):
                    j += 2
                    continue
                has_c = has_c or re.fullmatch(r"-[A-Za-z]*c[A-Za-z]*", bare[j]) is not None
                has_n = has_n or re.fullmatch(r"-[A-Za-z]*n[A-Za-z]*", bare[j]) is not None
                j += 1
            if has_c and j < L:
                if re.fullmatch(r"'[^']*'", raw[j]):
                    body = raw[j][1:-1]
                elif re.search(r"[$`\"]", raw[j]):
                    body = None
                    hits.append("a shell given an expanding command string")
                else:
                    body = bare[j]
                if body is not None and SHC_IN.search(body):
                    hits.append("a file sourced or a string run inside a shell's command string")
            elif not has_c and not has_n:
                if pin:
                    hits.append("a shell reading a pipe")
                if any(w.stdin_in or w.psub_in for w in words[ci:]):
                    hits.append("a shell reading a script from a redirection")
        for h in self.pending:   # a heredoc belongs to the program its command runs
            if h[3] is None:
                h[3] = prog
        execf = "exec" in chain or bare[0] == "exec"
        self.cmdwords.append((words[ci].s, eff, execf, any(w.out() for w in words[ci:]), hits))

    def judge(self, words, ci, piped_at):
        """The display spans of one finished command."""
        t = self.t
        if ci is None:
            out = []
            for w in words:
                m = ASSIGN.match(t, w.s)
                # a listed variable's plain assignment only: "+=" changes a printed command and is code (review 2)
                if m and t[m.end() - 2] != "+" and t[w.s:m.end() - 1] in self.dv:
                    out += self.cut(m.end(), w.e, w.subs)
            return out
        cw = t[words[ci].s:words[ci].e]
        args = words[ci + 1:]
        if cw == "printf":
            if args and t[args[0].s:args[0].e].startswith("-v"):   # printf -v NAME and printf -vNAME assign (review 2)
                return []
        elif cw not in DISPLAY_WORDS:
            return []
        # (review 2) output that goes anywhere but the terminal is code: any pipe (tee included: it can feed a shell),
        # a process substitution, or standard output redirected to a file; a redirection of standard error (2>…, >&2)
        # is not
        if piped_at is not None:
            return []
        if any(w.psub_out for w in args):
            return []
        if any(w.redir_out for w in words):
            return []
        # (review 4) standard error sent to a file, and standard output sent after it (>&2): the order is not weighed
        if any(w.err_file for w in words) and any(w.to_err for w in words):
            return []
        out = []
        for w in args:
            out += self.cut(w.s, w.e, w.subs)
        return out

    @staticmethod
    def cut(s, e, subs):
        """[s, e) as display text, less each command substitution in it, plus that substitution's own display spans."""
        out, at = [], s
        for ss, se, inner in sorted(subs):
            if ss < at or se > e:
                continue
            if ss > at:
                out.append((at, ss))
            out += inner
            at = se
        if at < e:
            out.append((at, e))
        return out

    def bodies(self, i):
        t, n = self.t, self.n
        for delim, strip, quoted, owner in self.pending:
            while True:
                if i >= n:
                    raise ParseError(f"heredoc {delim!r} never ends")
                j = t.find("\n", i)
                j = n if j < 0 else j
                line = t[i:j]
                if (line.lstrip("\t") if strip else line) == delim:
                    i = j + 1
                    break
                self.mask[i:j] = b"H" * (j - i)   # a heredoc body: code (PHP, sums, texts)
                # (review 5) quoted, so nothing in it expands; read by cat
                if delim == "PHP" and quoted and owner == "cat":
                    self.php_lines.add(i)
                i = j + 1
        self.pending = []
        return i

    # ── a word at command level ──
    def word(self, i):
        t, n = self.t, self.n
        w = _Word(i)
        while i < n:
            m = _WORDRUN.match(t, i)
            if m:
                i = m.end()
                continue
            c = t[i]
            if c in " \t\n;|()" or (c == "\\" and t.startswith("\\\n", i)):
                if c == "(" and i > w.s and t[i - 1] == "=":
                    i, _ = self.cmds(i + 1, ")", array=True)   # an array assignment: its contents are code
                    continue
                break
            if c == "&":
                if t.startswith("&>", i):   # &> — both streams to a file; never a zero-length word (review 3)
                    w.redir_out = True
                    i += 1
                    continue
                if i > w.s and t[i - 1] in "<>":
                    i += 1
                    continue
                break
            if c == "\\":
                i += 2
            elif c == "'":
                j = t.find("'", i + 1)
                if j < 0:
                    raise ParseError(f"an unclosed ' at offset {i}")
                self.mask[i:j + 1] = b"Q" * (j + 1 - i)   # single-quoted text: code that no shell expands here
                i = j + 1
            elif c == '"':
                i = self.dq(i + 1, w)
            elif c == "`":
                s = i
                i, inner = self.cmds(i + 1, "`")
                w.subs.append((s, i, inner))
            elif c == "$":
                i = self.dollar(i, w)
            elif c in "<>":
                pre = t[w.s:i]
                # (review 5) standard input, unless another descriptor is named
                fd_in = not (pre.isdigit() and pre != "0")
                if t.startswith("<<<", i):
                    w.stdin_in = w.stdin_in or fd_in
                    i += 3
                elif t.startswith("<<", i):
                    w.stdin_in = w.stdin_in or fd_in
                    i = self.heredoc_op(i)
                elif i + 1 < n and t[i + 1] == "(":
                    s = i
                    if c == ">":
                        w.psub_out = True
                    else:
                        w.psub_in = True
                    i, inner = self.cmds(i + 2, ")")
                    w.subs.append((s, i, inner))
                elif c == ">":   # spaced or glued (review 3); by descriptor (reviews 4 and 5)
                    k = 2 if t.startswith((">>", ">|"), i) else 1
                    fd = int(pre) if pre.isdigit() else 1
                    # a duplication or a close: >&2 is standard error; 3>&1, 2>&1 move nothing out
                    if t.startswith("&", i + k):
                        if fd == 1:
                            if t.startswith("&2", i + k) and not t[i + k + 2:i + k + 3].isdigit():
                                w.to_err = True
                            else:
                                w.redir_out = True
                    else:
                        tgt = re.compile(r"[ \t]*([^ \t\n;|&()<>]*)").match(t, i + k).group(1)
                        if fd == 1:
                            w.redir_out = True
                        elif fd == 2 and tgt != "/dev/null":
                            w.err_file = True
                        # another descriptor: what is written to it is judged where it is written (>&N)
                    i += k
                else:
                    w.stdin_in = w.stdin_in or fd_in
                    i += 1
            else:
                i += 1
        w.e = i
        return w

    def heredoc_op(self, i):
        t = self.t
        i += 2
        strip = t.startswith("-", i)
        if strip:
            i += 1
        while t[i] in " \t":
            i += 1
        m = re.compile(r"'([^']*)'|\"([^\"]*)\"|\\?([A-Za-z_][A-Za-z0-9_]*)").match(t, i)
        if not m:
            raise ParseError(f"a heredoc delimiter could not be read at offset {i}")
        quoted = m.group(1) is not None or m.group(2) is not None or t[m.start()] == "\\"
        delim = m.group(1) if m.group(1) is not None else m.group(2) if m.group(2) is not None else m.group(3)
        self.pending.append([delim, strip, quoted, None])   # the owner is the program its command runs (record)
        return m.end()

    def dollar(self, i, w):
        t = self.t
        if t.startswith("$((", i):
            return self.arith(i + 3, w)
        if t.startswith("$(", i):
            s = i
            i, inner = self.cmds(i + 2, ")")
            w.subs.append((s, i, inner))
            return i
        if t.startswith("${", i):
            return self.brace(i + 2, w)
        if t.startswith("$'", i):
            j = i + 2
            while t[j] != "'":
                j += 2 if t[j] == "\\" else 1
            return j + 1
        if t.startswith('$"', i):
            return self.dq(i + 2, w)
        if i + 1 < self.n and t[i + 1] in "$?#!@*-0123456789":
            return i + 2   # a special parameter, whole: "$$" is never $ then $"…"
        return i + 1

    def dq(self, i, w):
        t, n = self.t, self.n
        while i < n:
            m = _DQRUN.match(t, i)
            if m:
                i = m.end()
                continue
            c = t[i]
            if c == '"':
                return i + 1
            if c == "\\":
                i += 2
            elif c == "`":
                s = i
                i, inner = self.cmds(i + 1, "`")
                w.subs.append((s, i, inner))
            else:
                i = self.dollar(i, w)
        raise ParseError("an unclosed double quote")

    def brace(self, i, w):
        t, n = self.t, self.n
        while i < n:
            m = _BRRUN.match(t, i)
            if m:
                i = m.end()
                continue
            c = t[i]
            if c == "}":
                return i + 1
            if c == "\\":
                i += 2
            elif c == "'":
                i = t.index("'", i + 1) + 1
            elif c == '"':
                i = self.dq(i + 1, w)
            elif c == "`":
                s = i
                i, inner = self.cmds(i + 1, "`")
                w.subs.append((s, i, inner))
            else:
                i = self.dollar(i, w)
        raise ParseError("an unclosed ${")

    def arith(self, i, w):
        """an arithmetic expression; a command substitution inside it is recorded in w.subs like any other (review 4)"""
        t, n, depth = self.t, self.n, 0
        while i < n:
            c = t[i]
            if c == "$":
                i = self.dollar(i, w)
                continue
            if c == "`":
                s = i
                i, inner = self.cmds(i + 1, "`")
                w.subs.append((s, i, inner))
                continue
            if c == '"':
                i = self.dq(i + 1, w)
                continue
            if c == "(":
                depth += 1
            elif c == ")":
                if depth == 0:
                    if t.startswith("))", i):
                        return i + 2
                    raise ParseError(f"an arithmetic expression not closed by '))' at offset {i}")
                depth -= 1
            i += 1
        raise ParseError("an unclosed arithmetic expression")


# ── the views the checks read ──
class View:
    def __init__(self, t):
        self.t = t
        tok = Tok(t, DISPLAY_VARS)
        self.mask, self.cmdwords = tok.mask, tok.cmdwords
        self.lines = []   # (lineno, raw, code): code keeps the code characters (C, Q, H), every other one a space
        self.shell = {}   # lineno -> the unquoted shell code alone (C)
        self.skipped = set()
        at = 0
        for n, raw in enumerate(t.split("\n"), 1):
            m = self.mask[at:at + len(raw)]
            lead = len(raw) - len(raw.lstrip())
            # (review 3, review 4) a line is skipped only as a PHP comment: // or # first, in the body of a heredoc
            # delimited PHP, the whole line H — never by its raw prefix, never in a quoted string or another heredoc
            # (review 5) a quoted PHP heredoc read by cat only, and never a line holding ?>, which ends a PHP comment
            if raw.lstrip().startswith(("#", "//")) and at in tok.php_lines and all(b == 72 for b in m[lead:]) \
                    and "?>" not in raw:
                code, sh = "", ""
                self.skipped.add(n)
            else:
                code = "".join(ch if m[k] in (67, 72, 81) else " " for k, ch in enumerate(raw))
                sh = "".join(ch if m[k] == 67 else " " for k, ch in enumerate(raw))
            self.lines.append((n, raw, code))
            self.shell[n] = sh
            at += len(raw) + 1

    def code_lines(self):
        return [(n, raw, code) for n, raw, code in self.lines if code.strip()]

    def skip(self, n):
        return n in self.skipped or not self.lines[n - 1][2].strip()

    def cls_at(self, off):
        return chr(self.mask[off])


def _func(t, name):
    m = re.search(rf"(?ms)^{re.escape(name)}\(\) \{{\n(.*?)^\}}", t)
    return m.group(1) if m else None


def _qf_php(t):
    m = re.search(r"(?ms)^QF_PHP=\"\$\(cat <<'PHP'\n(.*?)^PHP\n", t)
    return (m.group(1), m.start(1)) if m else (None, None)


def _modes(php):
    """QF_PHP's modes: name → its body (from its case label to the next one)."""
    starts = [(m.group(1), m.start()) for m in re.finditer(r"(?m)^    case '([a-z0-9]+)':", php)]
    out = {}
    for k, (name, s) in enumerate(starts):
        e = starts[k + 1][1] if k + 1 < len(starts) else len(php)
        if name in out:
            raise SystemExit(f"KEEP CHECK: QF_PHP mode {name!r} is labelled twice")
        out[name] = php[s:e]
    return out


def _php_code(body):
    return [l for l in body.split("\n") if l.strip() and not l.lstrip().startswith("//")]


def _code_lines_once(self):
    """(5.18.109) the view's code lines, computed once per text: the weakened copies judge some two hundred texts"""
    if self.__dict__.get("_code_lines") is None:
        self._code_lines = [(n, raw, code) for n, raw, code in self.lines if code.strip()]
    return self._code_lines


View.code_lines = _code_lines_once


# ── K1 — no clear, no by-hand put-back; the switch tool only shown or checked, on copies; the wrapper only in display
#    text; no setting ever written by the deploy or its rollback (root docs/81 §R.6.4; RD8, RD29); the drain gone ──
# The act, not the word (root docs/76 §T.8): a key set by a tool's verb, given to set_config's --key or named in a
# settings write, in code — display text names them freely (owner_cmds' printed commands, the stops, the summary). The
# act clause covers thirteen keys (RD29): the five switches 5.18.108 kept (Part QF's two; K's, Q's and W.1's), Parts E,
# V and U's three switches, Part E's four settings and ai_plan_exclude_ids — the eight new keys being those the pin's
# set_config manages and 5.18.108's does not, read off Git (_configure). SC-CA1 (RD15) runs the installed set_config on
# a throwaway folder of its own: its one run site, ctx["evu"]["sc_run_site"], gives --key a variable and is the one
# closed exception — sc_run called once from sc_no and from sc_after with a literal key of its closed set (Part E's
# four settings, ai_plan_exclude_ids and Part QF's order control), each of them, and from nowhere else. The drain (QD15)
# stays retired: burst-drain in no code, live or on a copy.
CARRIED_SWITCHES = ("quote_fees_enabled", "connection_quote_full_enabled", "quoted_no_prices_enabled",
                    "connection_quote_enabled", "ai_burst_merge_enabled")   # 5.18.108's five (QD28)
O15_KEY = "ai_plan_exclude_ids"   # O15's setting (RD22, RD38)
ACT_SAYS = ("set by a tool's verb", "given to set_config's --key", "named in a settings write")
SC_VAR_KEY = re.compile(r"--key(?:\s+|=)[\"']?\$")
SC_CALL = re.compile(r"(?<![\w-])sc_(run|no)\b(?!\(\))")


def _acts(keys):
    """the act clauses over KEYS: a tool's verb, set_config's --key, a settings write"""
    sw = "(" + "|".join(sorted(keys, key=len, reverse=True)) + r")\b"
    return (re.compile(r"\b(?:set|on|off|skip|erase)\s+[\"']?" + sw), re.compile(r"--key(?:\s+|=)[\"']?" + sw),
            re.compile(r"(?:saveOverrides|writeKycFile)\s*\([^;]*?" + sw))


def _func_lines(v, name):
    """the line numbers of a top-level function's body: from its 'name() {' line to the next line that is '}'"""
    start = [n for n, raw, _ in v.lines if raw.startswith(f"{name}() {{")]
    if len(start) != 1:
        return set()
    end = next((n for n, raw, _ in v.lines if n > start[0] and raw == "}"), None)
    return set(range(start[0], (end or start[0]) + 1))


SHA_LINE = re.compile(r"^[0-9a-f]{64}  tools/(?:sales_followup|set_config)\.php$")
# the whole line one plain assignment, nothing expanded or run
EXPECTED_LINE = re.compile(r'^EXPECTED_CHANGED="[^"$`;&|]*"$')
# the grep's own file argument
GREP_ARG = re.compile(r"""\bgrep -[A-Za-z]+ (?:'[^']*'|"(?:[^"\\]|\\.)*") "\$DEST/tools/$""")
Q6_RUN = "sh -c 'php \"$1/tools/"   # Q-CA6's one run, inside its single-quoted sh -c


def _reader(n, raw, code, pos, extra=()):
    """is the tool name at code[pos] in a reading context (§T.14, per occurrence, never per line)?"""
    if SHA_LINE.match(raw):
        return True
    if EXPECTED_LINE.match(raw):
        return True
    if code[max(0, pos - 14):pos] == "pb_tool tools/":
        return True
    return any(f(n, raw, code, pos) for f in extra)
QF_DEF = 'QF_TOOL="tools/sales_followup.php"; QF_REPORT="tools/sales_followup_report.php"; QF_WRAPPER="scripts/sales-followup.sh"'


def k1(v):
    bad = []
    body = _func_lines(v, "qf_tool")
    qt = [n for n, raw, code in v.code_lines() for _ in re.finditer(r"\$\{?QF_TOOL\b", code)]
    if len(qt) != 1 or qt[0] not in body:
        bad.append(("K1", f"$QF_TOOL in code {len(qt)} time(s), not once inside qf_tool's body (lines {qt[:4]})"))
    for n, raw, code in v.code_lines():
        for m in re.finditer(r"sales_followup\.php|sales-followup\.sh", code):
            if raw == QF_DEF or _reader(n, raw, code, m.start()):
                continue
            bad.append(("K1", f"line {n}: the switch tool named in code outside its readers ({raw.strip()[:90]})"))
    for n, raw, code in v.code_lines():
        if re.search(r"\b(qf_clear_and_baseline|qf_byhand)\b", code):
            bad.append(("K1", f"line {n}: a clear call ({raw.strip()[:80]})"))
        for m in re.finditer(r'qf_tool "\$[A-Za-z0-9_]+(?:/ss)?" ([A-Za-z-]+)', code):
            if m.group(1) not in ("show", "--check", "doctor"):
                bad.append(("K1", f"line {n}: the switch tool runs {m.group(1)}"))
        if re.search(r"\$\{?QF_WRAPPER\b", code):
            bad.append(("K1", f"line {n}: the wrapper outside display text"))
        for rx, what in zip(CFG["act"], ACT_SAYS):
            for m in rx.finditer(code):
                bad.append(("K1", f"line {n}: the key {m.group(1)} {what} outside display text — the deploy and its rollback "
                                  f"write no setting (root docs/81 §R.6.4; RD8, RD29) ({raw.strip()[:90]})"))
        if "burst-drain" in code:
            bad.append(("K1", f"line {n}: burst-drain in code — the drain reading retired with the drain (QD15), live and "
                              f"on a copy alike ({raw.strip()[:90]})"))
    return bad + _k1_sc(v)


def _k1_sc(v):
    """SC-CA1's closed exception (root docs/81 §R.6 RD15; HANDOFF.md: one run site, a K1, K5 and Z2 exception)"""
    bad, site = [], CFG["sc_site"]
    run_b, no_b, after_b = (_func_lines(v, f) for f in ("sc_run", "sc_no", "sc_after"))
    at = [n for n, raw, _ in v.code_lines() if site in raw]
    if len(at) != 1 or at[0] not in run_b or v.lines[at[0] - 1][1].count(site) != 1:
        bad.append(("K1", f"SC-CA1's run site is found on {len(at)} line(s), not once inside sc_run — its one closed "
                          "exception (root docs/81 §R.6 RD15)"))
    for n, raw, code in v.code_lines():
        for m in SC_VAR_KEY.finditer(code):
            if at == [n] and n in run_b and code.count("--key") == 1:
                continue
            bad.append(("K1", f"line {n}: a key given to --key through a variable outside SC-CA1's one run site — any key "
                              f"could be written so ({raw.strip()[:90]})"))
    wraps, keys = 0, set()
    for n, raw, code in v.code_lines():
        for m in SC_CALL.finditer(code):
            rest = code[m.end():]
            if n in no_b and m.group(1) == "run" and rest.startswith(' "$1" "$2" "$3"'):
                wraps += 1
                continue
            km = re.match(r' "\$inst" ([a-z_]+)(?=[\s"])', rest)
            if n in after_b and km and km.group(1) in CFG["sc_keys"]:
                keys.add(km.group(1))
                continue
            if n in after_b and km:
                bad.append(("K1", f"line {n}: SC-CA1's run (sc_{m.group(1)}) given {km.group(1)}, outside its closed set — "
                                  "Part E's four settings, ai_plan_exclude_ids and Part QF's order control (RD15)"))
            else:
                bad.append(("K1", f"line {n}: SC-CA1's run (sc_{m.group(1)}) called other than from sc_after with a literal key, "
                                  f"or once from sc_no ({raw.strip()[:90]})"))
    if wraps != 1 or keys != CFG["sc_keys"]:
        bad.append(("K1", f"SC-CA1's runs cover {len(keys)} of its {len(CFG['sc_keys'])} keys and sc_no hands its key on "
                          f"{wraps} time(s) — its closed set is to be covered whole, through sc_no once (RD15)"))
    return bad


# ── K2 — LK-CA1 defined with its comparison and both verdicts, called once, from qf_after ──
def k2(v):
    bad, t = [], v.t
    body = _func(t, "lk_ca1")
    if not body or 'ok "LK-CA1' not in body or 'bad "LK-CA1' not in body or '"$(lk_map "$LK_B1")"' not in body:
        bad.append(("K2", "lk_ca1 is not defined with its comparison and both verdicts"))
    qa = _func(t, "qf_after")
    calls = [raw for _, raw, code in v.code_lines() if re.match(r"\s+lk_ca1\b", code)]
    if not qa or len(calls) != 1 or not re.search(r"(?m)^\s+lk_ca1\b", qa):
        bad.append(("K2", f"LK-CA1 is not called once from qf_after ({len(calls)} call(s))"))
    return bad


# ── K3 — V1 runs no QF-RB1 and no switch-tool verb before do_rollback; qf_rb1 is in no code (carried; V1's line as
#    partR writes it for 5.18.109, naming Parts E, V and U's switches beside Part QF's) ──
def k3(v):
    bad = []
    v1 = [(n, code) for n, raw, code in v.code_lines() if V1_TEXT in raw]
    if len(v1) != 1:
        return [("K3", f"V1's automatic rollback line found {len(v1)} times")]
    n, code = v1[0]
    if not re.search(r"\bif do_rollback; then QCV1_RB=ok; else QCV1_RB=failed; fi", code):
        bad.append(("K3", f"line {n}: V1 does not run do_rollback and record its outcome"))
    else:
        before = code.split("do_rollback")[0]
        if re.search(r"\bqf_rb1\b|\bqf_tool\b|\$\{?QF_WRAPPER\b|\$\{?QF_TOOL\b|sales-followup\.sh|sales_followup\.php", before):
            bad.append(("K3", f"line {n}: V1 runs QF-RB1 or the switch tool before its put-back"))
    if any(re.search(r"\bqf_rb1\b", code) for _, _, code in v.code_lines()):
        bad.append(("K3", "qf_rb1 is in the code"))
    return bad


# ── K4 — quote_followup_state's never-fell count over its rows NOT LIKE 'list_last:%' (carried) ──
def k4(v):
    bad, t = [], v.t
    kept = [raw for _, raw, code in v.code_lines() if "'quote_followup_state_kept:'" in raw]
    if len(kept) != 1 or "$cnt('quote_followup_state', \" WHERE k NOT LIKE 'list_last:%'\")" not in kept[0]:
        bad.append(("K4", "quote_followup_state's never-fell count is not taken over its rows NOT LIKE 'list_last:%'"))
    lists = re.findall(r"foreach \(\[('quote_tracker'[^\]]*)\] as \$t\)", t)
    if len(lists) != 1 or "'quote_followup_state'" in lists[0]:
        bad.append(("K4", f"the tables that never fall: {len(lists)} list(s), or quote_followup_state counted whole among them"))
    return bad


# ── K4b — 5.18.109 (root docs/81 §R.6.3 RD5; §R.6.5 RD27): 093's first apply, revived from 5.18.107's machinery for 092
#    (wip/derive-5.18.107/keepcheck107.py's K4b, re-pointed). lk_rows_judge accepts the _schema_checks rows by exact
#    equality, or with exactly the one row MIG109_SC adds where lk_mg_g1 reads 093 absent, else FAIL; lk_mg_g1 reads
#    MG-G1's verdict by mode — this run's, the state file's MG_G1 in --after-only, the rollback's own stage-A ledger in
#    --rollback (092 last: absent); MG_G1 is written to the state file; db_judge takes a sixth word and reads 093's
#    apply through db_mig109; R7 wants 093 applied on a first deploy, the same on a redeploy, either in --after-only and
#    loose either against the deploy's record; RB either only where the rollback's stage A read 092 last; LK-CA2 and
#    LK-RB1 go through lk_rows_judge. 5.18.108's names retired with 092's first apply stay out of the code
#    (ctx["mg109"]) ──
K4B_EQ = 'if [ "$sca" = "$scb" ]; then ok "$c every _schema_checks row unchanged $w'
K4B_X = ("scx=\"$(printf '%s\\n' \"$scb\" \"${MIG109_SC%%:*}:${MIG109_SC##*:}/${MIG109_SC##*:}\" | tr ',' '\\n' | "
         "grep -v '^-*$' | sort | paste -sd, -)\"")
K4B_CMP = "[ \"$(printf '%s' \"$sca\" | tr ',' '\\n' | sort | paste -sd, -)\" = \"$scx\" ]"
K4B_ONE = "elif [ \"$(lk_mg_g1)\" = \"absent\" ] && " + K4B_CMP + "; then ok \"$c every _schema_checks row unchanged $w but one added"
K4B_FAIL = 'else bad "$c a _schema_checks row changed $w'
K4B_G1 = ('case "$MODE" in after) sed -n \'s/^MG_G1=//p\' "$STATE" 2>/dev/null | tail -n1 ;; rollback) case "${DBS_A:-}" in '
          '*" ledger="*":$MIG107_LAST:"*) printf absent ;; *" ledger="*":$MIG109_LAST:"*) printf present ;; esac ;; '
          '*) printf \'%s\' "${MG_G1:-}" ;; esac;')
DBJ_WANT = 'local b="$2" n="$3" bs ns bl nl want="${6:-same}"'
DBJ_MG = 'local mg="same"; [ "$bl" = "$nl" ] || mg="$(db_mig109 "$bl" "$nl")"'
DBJ_CASE = 'case "$want|$mg" in same\\|same|applied\\|applied|either\\|same|either\\|applied) ;; *) mg="other" ;; esac'
DBM_RULE = ('if [ "$bf|$bc" = "$MIG107_LAST|${MIG107_LAST_MD5:0:16}" ] && [ "$nf|$nc" = "$MIG109_LAST|${MIG109_LAST_MD5:0:16}" ] '
            '&& [ "$nr" = "$((br + MIG109_N))" ]; then echo applied; else echo other; fi')
R7_SIX = '"$( [ "$MODE" = "deploy" ] && { [ "${MG_G1:-}" = "present" ] && echo same || echo applied; } || echo either )"'
RB_SIX = '"$(case "${DBS_A:-}" in *" ledger="*":$MIG107_LAST:"*) echo either ;; *) echo same ;; esac)"'
DBJ_CALLS = ('db_judge R7 "${DBS_A:-}" "$DBS_R" "since this run\'s stage A" strict ' + R7_SIX,
             'db_judge R7 "$DB_REC" "$DBS_R" "since the deploy\'s stage A (its state file)" loose either',
             'db_judge RB "${DBS_A:-}" "$DBS_RB" "across the rollback" strict ' + RB_SIX)


def k4b(v):
    bad, t = [], v.t
    body = _func(t, "lk_rows_judge")
    if body is None:
        return [("K4b", "lk_rows_judge is not defined")]
    lines = [l.strip() for l in body.split("\n") if l.strip() and not l.lstrip().startswith("#")]
    eq = [k for k, l in enumerate(lines) if l.startswith(K4B_EQ)]
    one = [k for k, l in enumerate(lines) if l.startswith(K4B_ONE)]
    sx = [k for k, l in enumerate(lines) if l == K4B_X]
    if len(eq) != 1:
        bad.append(("K4b", f"lk_rows_judge's exact equality of the _schema_checks rows found {len(eq)} times, not once"))
    if len(one) != 1 or len(sx) != 1:
        bad.append(("K4b", "lk_rows_judge does not accept exactly the one row MIG109_SC adds, only where lk_mg_g1 reads 093 "
                           "absent (RD5, RD27)"))
    elif eq and not (sx[0] < eq[0] < one[0] and one[0] + 1 < len(lines) and lines[one[0] + 1].startswith(K4B_FAIL)):
        bad.append(("K4b", "lk_rows_judge's verdicts are not the exact equality, then the one row, then FAIL"))
    if len([l for l in body.split("\n") if "_schema_checks" in l and re.search(r"\bok\b", l)]) != 2:
        bad.append(("K4b", "lk_rows_judge has an acceptance of the _schema_checks rows other than the two"))
    if re.findall(r"(?m)^MIG109_SC=(.*)$", t) != [f'"{CFG["sc_row"]}"']:
        bad.append(("K4b", "MIG109_SC is not defined once as 093's own _schema_checks row, read off Git (RD5)"))
    if re.findall(r"(?m)^lk_mg_g1\(\) \{ (.*) \}$", t) != [K4B_G1]:
        bad.append(("K4b", "lk_mg_g1 does not read MG-G1's verdict by mode — this run's, the state file's in --after-only, the "
                           "rollback's own stage-A ledger in --rollback (RD27)"))
    lasts = re.findall(r'(?m)^(MIG10[79])_LAST="([^"]*)"; \1_LAST_MD5="([0-9a-f]*)"$', t)
    if sorted(lasts) != sorted(CFG["lasts"]) or re.findall(r"(?m)^MIG109_N=(.*)$", t) != [str(CFG["n_added"])]:
        bad.append(("K4b", "MIG107_LAST and MIG109_LAST are not 5.18.108's last migration and 093, each with its md5 as Git "
                           "gives it, or MIG109_N is not the count added — db_mig109 and lk_mg_g1 would read others"))
    cl = v.code_lines()
    st = [n for n, raw, code in cl if "MG_G1=%s\\n" in code and '"${MG_G1:-}"' in code and '>> "$STATE"' in code]
    if len(st) != 1:
        bad.append(("K4b", f"MG_G1 is not written to the state file once ({len(st)}) — --after-only's lk_mg_g1 reads it (RD5)"))
    for c in ("LK-CA2", "LK-RB1"):
        if len([1 for _, _, code in cl if f"lk_rows_judge {c} " in code]) != 1:
            bad.append(("K4b", f"{c} does not go through lk_rows_judge once (RD27: LK-RB1 through lk_mg_g1)"))
    dl = _func_lines(v, "db_judge")
    dbody = [v.lines[n - 1][2] for n in sorted(dl)]
    if not dl or [sum(c.count(s) for c in dbody) for s in (DBJ_WANT, DBJ_MG, DBJ_CASE)] != [1, 1, 1] \
            or any(re.search(r"\$\{?[7-9@*]", c) for c in dbody):
        bad.append(("K4b", "db_judge does not judge the ledger by its sixth word, 093's apply read through db_mig109 (RD5)"))
    ml = _func_lines(v, "db_mig109")
    if sum(v.lines[n - 1][1].count(DBM_RULE) for n in ml) != 1:   # the raw line: echo's words are display text
        bad.append(("K4b", "db_mig109's applied rule is not 5.18.108's last migration, then 093, exactly MIG109_N rows more, "
                           "each checksum the file's"))
    calls, other = [], []
    for n, raw, code in cl:
        if n in dl or "db_judge" not in code:
            continue
        for m in re.finditer(r"\bdb_judge\b", code):
            c = [k for k, s in enumerate(DBJ_CALLS) if code.startswith(s, m.start())
                 and code[m.start() + len(s):m.start() + len(s) + 1] in ("", " ", "\t", ";")]
            if c:
                calls.append(c[0])
            else:
                other.append(n)
    if sorted(calls) != [0, 1, 2] or other:
        bad.append(("K4b", f"db_judge is called {sorted(calls)}, and otherwise on lines {other[:3]} — R7 strict, 093 applied, "
                           "the same or either by MG-G1; R7 loose either; RB strict, either only where the rollback's stage "
                           "A read 092 last (RD5, RD27)"))
    for n, raw, code in cl:
        for m in CFG["k4b_rx"].finditer(code):
            bad.append(("K4b", f"line {n}: {m.group(1)} in the code — retired with 092's first apply, not revived for 093"))
    return bad


# ── K5 — no writer of a key in the code; three known exceptions; the named display variables assigned once, each in its
#    known form, printed, never run (root docs/81 §R.6.4; §R.6.5 RD29, RD36, RD37, RVC-4, RVS-11) ──
# A writer: saveOverrides, writeKycFile, a ->save of kyc_config.json, a run of tools/set_config.php, of
# tools/seed_knowledge.php (the Knowledge Base's write, RD37) or of the wording script (scripts/fw-wording.sh or .php,
# RVS-11), or the switch tool's verbs — none in code but SLR_PHP's throwaway save, Q-CA6's throwaway run and SC-CA1's
# (RD15), each on a folder of its own under /tmp. The display variables (partDV's, ctx["dv109"]): five known forms,
# built here from the keys and values the parts hand over and equal, variable by variable, to partDV's right-hand
# sides — the set_config owner form (Part QF's four, Parts E, V and U's off and on, O15's ids), its --clear variant
# (O15's clear, RD34), 5.18.108's git-archive repair re-keyed (RD8, RD31, RVC-4), the seed tool's form (RD37) and
# fw-wording.sh's header form, with no LOGW (RVS-11). Every one naming tools/set_config.php carries RD36's filter right
# before its $(LOGW …); none is empty (RD29). rb_var, which prints one of them to its caller, is called only inside
# display text.
WRITER = re.compile(r"saveOverrides\s*\(|writeKycFile\s*\(|->save\(\s*[\"']kyc_config\.json[\"']"
                    r"|(?<![\w./-])php\s+[\"']?[^\s\"']*tools/(?:set_config|seed_knowledge)\.php"
                    r"|(?<![\w./-])php\s+[\"']?[^\s\"']*scripts/fw-wording\.php"
                    r"|(?<![\w.-])(?:bash|sh)\s+[\"']?[^\s\"';|&()]*scripts/fw-wording\.sh"
                    r"|(?:qf_tool\s+\"\$[A-Za-z0-9_]+(?:/ss)?\"|sales-followup\.sh[\"']?|sales_followup\.php[\"']?)\s+(?:on|off|skip|set|erase)\b")
SET_CONFIG = "docker exec -u $DB_OWNER -e DN_DATA_DIR=$PDD_IN $CONTAINER php $IN_CONTAINER/tools/set_config.php"
CUT = "2>&1 | sed '/^  AI SETTINGS\\$/,\\$d'"
SEED = "docker exec -u $DB_OWNER $CONTAINER php $IN_CONTAINER/tools/seed_knowledge.php --refresh-seeded"
HEADER_FORM = "cd $REPO && git pull origin $BRANCH && bash scripts/fw-wording.sh"
FILTERED = re.compile(re.escape(CUT) + r" \$\(LOGW [a-z0-9_-]+\)$")


def _owner(key, val, lab):
    """the set_config owner form (5.18.107's K and Q form, carried by 5.18.108): the installed tool, as the book's owner,
    on the live data folder, its output cut where the settings listing begins (RD36), its own log"""
    return f"{SET_CONFIG} --key {key} --value {val} {CUT} $(LOGW {lab}-{key})"


def _clear(key):
    """the owner form with --clear in place of --value (RD34's remedy)"""
    return f"{SET_CONFIG} --key {key} --clear {CUT} $(LOGW clear-{key})"


def _repair(key):
    """RD8's repair for KEY (5.18.108's QD14 form, re-keyed: RD31, RVC-4), one literal right-hand side: the release
    commit's lib/, profiles/ and tools/ from Git into a folder of the book's owner's own in the container's /tmp, its
    set_config run there on the live data folder with a vault of its own in that folder, value 0, the folder removed
    after, its exit status kept, its output cut, its own log"""
    return (r"""git -C $REPO archive $EXPECTED_PLUGIN_COMMIT $PLUGIN/lib $PLUGIN/profiles $PLUGIN/tools | docker exec -i -u $DB_OWNER $CONTAINER sh -c 'd=\$(mktemp -d) && tar -xf - -C \"\$d\" && DN_DATA_DIR=\"\$1\" DN_VAULT_FILE=\"\$d/vault.json\" php \"\$d/\$2/tools/set_config.php\" --key \"\$3\" --value 0; r=\$?; [ -z \"\$d\" ] || rm -rf -- \"\$d\"; exit \$r' _ $PDD_IN $PLUGIN """
            + f"{key} {CUT} $(LOGW repair-{key})")


def _seed(keys, part, dry):
    """the seed tool's form (RD37): the installed tools/seed_knowledge.php as the book's owner, on part PART's rows"""
    return f"{SEED} --only={','.join(keys)}{' --dry-run' if dry else ''} $(LOGW knowledge-part{part}{'-dry-run' if dry else ''})"


def k5(v):
    bad, t = [], v.t
    cl = v.code_lines()
    hits = []
    for n, raw, code in cl:
        for m in WRITER.finditer(code):
            hits.append((n, raw, m.group(0)))
    slr = [h for h in hits if '->save("kyc_config.json", ["tenant_profile" => $profile])' in h[1]
           and "SqliteStore::create($__live)" in h[1]]
    qca6 = [h for h in hits if "tools/set_config.php" in h[2] and "ucrm_quote_organization_id" in h[1]
            and "--value disabled" in h[1] and 'DN_DATA_DIR="$d"' in h[1] and 'DN_VAULT_FILE="$d/vault.json"' in h[1]]
    scca1 = [h for h in hits if "tools/set_config.php" in h[2] and CFG["sc_site"] in h[1] and 'DN_DATA_DIR="$d"' in h[1]]
    rest = [h for h in hits if h not in slr and h not in qca6 and h not in scca1]
    if len(slr) != 1:
        bad.append(("K5", f"SLR_PHP's throwaway save found {len(slr)} times"))
    elif '$__live = $tmp . "/plugins/.dishnet-hybrid-sudan-data"' not in t or "[$root, $tmp, $profile, $mode] = array_slice($argv, 1, 4);" not in t:
        bad.append(("K5", "SLR_PHP's save is not shown to be under its throwaway folder"))
    if len(qca6) != 1:
        bad.append(("K5", f"Q-CA6's throwaway set_config run found {len(qca6)} times"))
    else:
        qn = qca6[0][0]
        ctxl = "\n".join(raw for n, raw, _ in v.lines[max(0, qn - 6):qn - 1])
        if not re.search(r'(?m)^\s*d="/tmp/dnb-\$EXPECTED_VERSION-qca6-\$TS-\$\$-\$RANDOM"$', ctxl):
            bad.append(("K5", "Q-CA6's data folder is not shown to be the run's own under /tmp"))
    run_b = _func_lines(v, "sc_run")
    if len(scca1) != 1:
        bad.append(("K5", f"SC-CA1's throwaway set_config run found {len(scca1)} times"))
    else:
        sn = scca1[0][0]
        pre = "\n".join(v.lines[n - 1][1] for n in sorted(run_b) if n < sn)
        if sn not in run_b or not re.search(r'(?m)^\s*d="' + re.escape(CFG["sc_folder"]) + r'\$TS-\$\$-\$RANDOM"$', pre):
            bad.append(("K5", "SC-CA1's data folder is not shown to be its own under /tmp, made in sc_run before its run "
                              "(root docs/81 §R.6 RD15)"))
    if rest:
        bad.append(("K5", f"{len(rest)} writer(s) in the code besides the three exceptions — 5.18.109 writes no setting and "
                          "runs neither the seed tool nor the wording script (root docs/81 §R.6.4): "
                          + "; ".join(f"line {n}: {w}" for n, _, w in rest[:4])))
    q6n = {qca6[0][0]} if len(qca6) == 1 else set()
    scn = {scca1[0][0]} if len(scca1) == 1 else set()
    for n, raw, code in cl:
        if "set_config.php" not in code:
            continue
        labels = [x.span() for x in re.finditer(r'\bRB_[A-Z]+="\$RB_[A-Z]+ [^"$`;&|]*"', code)
                  if not re.search(r"(?<![\w./:-])(?:php|docker|sh|bash)\b", x.group(0))]
        for m in re.finditer(r"set_config\.php", code):
            if any(a < m.start() < b for a, b in labels):
                continue
            if _reader(n, raw, code, m.start(), extra=(
                    lambda n, raw, code, pos: bool(GREP_ARG.search(code[:pos])),
                    lambda n, raw, code, pos: n in q6n | scn and code.count("set_config.php") == 1
                    and code[max(0, pos - len(Q6_RUN)):pos] == Q6_RUN)):
                continue
            bad.append(("K5", f"line {n}: set_config.php named in code outside its readers and the two throwaway runs "
                              f"({raw.strip()[:90]})"))
    starts = [0]
    for _, r, _ in v.lines:
        starts.append(starts[-1] + len(r) + 1)
    cand = [(n, raw, code) for n, raw, code in cl if CFG["dv_any"].search(code)]
    exp = {}
    for m in CFG["dv_exp"].finditer(t):
        exp.setdefault(m.group(1), []).append(m.start())
    for var in DISPLAY_VARS:
        asg = [(n, raw) for n, raw, code in cand if var in code
               for _ in re.finditer(rf"(?<![\w$]){var}\+?=|\bprintf\s+-v\s*{var}\b|\b(?:read|declare|typeset|local|export|readonly)\b[^;&|\n]*\b{var}\b", code)]
        if len(asg) != 1:
            bad.append(("K5", f"{var} is assigned {len(asg)} times, not once"))
        else:
            n, raw = asg[0]
            m = re.match(rf'^\s*{var}="(.*)"$', raw)
            if not m:
                bad.append(("K5", f"line {n}: {var}'s assignment is not the whole command"))
            else:
                rhs = m.group(1)
                if rhs == "":
                    bad.append(("K5", f"line {n}: {var} is empty — a display variable that prints nothing (root docs/81 "
                                      "§R.6.5 RD29)"))
                if "tools/set_config.php" in rhs and (rhs.count(CUT) != 1 or not FILTERED.search(rhs)):
                    bad.append(("K5", f"line {n}: {var} names tools/set_config.php without RD36's filter right before its "
                                      "$(LOGW …) — set_config prints every setting after a save (root docs/81 §R.6.5 RD36)"))
                if var not in CFG["forms"]:
                    bad.append(("K5", f"line {n}: {var} has no known form"))
                elif rhs != CFG["forms"][var]:
                    bad.append(("K5", f"line {n}: {var} does not hold its command"))
            off = starts[n - 1] + raw.index(f"{var}=") + len(var) + 2
            if v.cls_at(off) != "D":
                bad.append(("K5", f"line {n}: {var}'s right-hand side is not display text"))
        shown = 0
        for p in exp.get(var, []):
            c = v.cls_at(p)
            n = t.count("\n", 0, p) + 1
            if n in v.skipped or c == "X":
                continue
            if c == "D":
                shown += 1
                continue
            pre = v.lines[n - 1][2][:p - starts[n - 1]]
            if re.search(r"(?:^|[;&|(){]|\bthen|\bdo|\belse)\s*\"?$", pre):
                how = "as a command word"
            elif re.search(r"\beval\s+\"?$", pre):
                how = "in eval"
            elif re.search(r"\b(?:sh|bash)\s+-c\s+\"?$", pre):
                how = "in sh -c or bash -c"
            else:
                how = "in code"
            bad.append(("K5", f"line {n}: {var} expanded {how}, not printed"))
        if shown == 0:
            bad.append(("K5", f"{var} is never printed"))
    for m in re.finditer(r"(?<![\w-])rb_var\b", t):
        p = m.start()
        n = t.count("\n", 0, p) + 1
        if v.cls_at(p) in ("X", "D") or n in v.skipped or t.startswith("rb_var() {", p):
            continue
        if not (t[p - 2:p] == "$(" and v.cls_at(p - 3) == "D"):
            bad.append(("K5", f"line {n}: rb_var called outside display text — it prints a display variable's command, so "
                              f"its output may only be printed (RB109) ({v.lines[n - 1][1].strip()[:80]})"))
    seen = {}
    for m in CFG["retired_rx"].finditer(t):
        if v.cls_at(m.start()) != "X" and (t.count("\n", 0, m.start()) + 1) not in v.skipped:
            seen.setdefault(m.group(1), []).append(m.start())
    for var in CFG["retired"]:
        if var in seen:
            bad.append(("K5", f"line {t.count(chr(10), 0, seen[var][0]) + 1}: {var}, a retired display variable, named outside "
                              f"a comment {len(seen[var])} time(s) (RD7, RD39)"))
    return bad


DESIGN77 = "docs/77-uganda-quotation-fields-5-18-108-design.md"
DESIGN80 = "docs/80-uganda-fee-wording-5-18-109-design.md"
DESIGN81 = "docs/81-uganda-price-hi-same-day-leads-5-18-109-design.md"
DECISIONS = "wip/build-5.18.109/owner-decisions.md"
COMMA = re.compile(r"(?<![\d,])\d{1,3}(?:,\d{3})+(?![\d,])")
UGX = re.compile(r"UGX\s?(\d{1,3}(?:,\d{3})+)(?![\d,])")


def k5b(v):
    bad, t = [], v.t
    tl = t.lower()
    for k, (kind, s) in enumerate(CFG["names"], 1):
        n = tl.count(s)
        if n:
            bad.append(("K5b", f"line {t.count(chr(10), 0, tl.find(s)) + 1}: a {kind} of the pin's catalogue (#{k}) is in the "
                               f"text {n} time(s) — no product or plan name is written into the script (RD24)"))
    for k, (rx, form, lit) in enumerate(CFG["amounts"], 1):
        at = [m.start() for m in rx.finditer(t)] if lit in t else []   # a literal first: K5b reads every copy
        if at:
            bad.append(("K5b", f"line {t.count(chr(10), 0, at[0]) + 1}: an amount of the design records (#{k}, {form}) is in "
                               f"the text {len(at)} time(s) — no amount is printed or pinned (RD24)"))
    o15 = [t.count("\n", 0, m.start()) + 1 for m in CFG["o15_pair"].finditer(t)]
    on_line = [n for n in o15 if v.lines[n - 1][1].startswith(CFG["o15_line"])]
    on_set = [n for n in o15 if re.match(rf'\s*{CFG["o15_set"]}="', v.lines[n - 1][1])]
    if len(on_line) != 1 or len(on_set) != 1 or len(o15) != 2:
        bad.append(("K5b", f"O15's ids are in the text {len(o15)} time(s) — to be once on FW_O15_IDS's line and once in "
                           f"O15's set command ({len(on_line)}, {len(on_set)}), and nowhere else (RD38: a parameter)"))
    after = _func_lines(v, "sc_after")
    bad_in = [t.count("\n", 0, m.start()) + 1 for m in CFG["ids_bad"].finditer(t)]
    if not bad_in or any(n not in after for n in bad_in):
        bad.append(("K5b", f"SC-CA1's refused input is in the text on lines {bad_in[:4]} — RD15's own, holding one of O15's "
                           "ids, it is allowed only in sc_after"))
    return bad


GONE_PRINTED = ("qf-wording-restore", "QF_RESTORE_CMD", "QD25", "INTERIM SENTENCE AFTER THE ROLLBACK", "§QF.16",
                "N-QF13 FIRST", "surcharge and plans", "tax-wording-restore", "fw-wording.sh --restore")
GONE_ANYWHERE = ("surcharge", "qf-wording-switch-on", "QD30")


def k5c(v):
    bad, t = [], v.t
    for s in GONE_PRINTED:
        at = [m.start() for m in re.finditer(re.escape(s), t)
              if v.cls_at(m.start()) != "X" and (t.count("\n", 0, m.start()) + 1) not in v.skipped]
        if at:
            bad.append(("K5c", f"line {t.count(chr(10), 0, at[0]) + 1}: {s!r} in printed text {len(at)} time(s) — retired "
                               "(root docs/81 §R.6.5 RD39, RVS-15; RD19: no wording restore is printed)"))
    tl = t.lower()
    for s in GONE_ANYWHERE:
        if s.lower() in tl:
            bad.append(("K5c", f"line {t.count(chr(10), 0, tl.find(s.lower())) + 1}: {s!r} anywhere in the text — the header "
                               "and the summary carry no surcharge, no qf-wording-switch-on.sh and no QD30 undo (RD23)"))
    return bad


# ── K6 — the trial and the list probes touch copies only; the modes running a MigrationRunner are trial, neg and
#    neg093 (093's own negative control, root docs/81 §R.6.3 RD5; neg092 stays retired); none of Parts E, V, U, FW and
#    O15's modes (ex, wb, fw, fx, ox) runs one, constructs a CrmApiClient or opens a book read-write (RD28) ──
def _call_dir_ok(v, n, mode):
    """the qf_php call on line n passes "$sub/code" "$sub", sub made by qf_copy earlier in the same function"""
    raw = v.lines[n - 1][1]
    if not re.search(rf'qf_php {mode} "\$sub/code" "\$sub"(?:\s|"|\)|$)', raw):
        return f"line {n}: qf_php {mode} is not given a copy (\"$sub/code\" \"$sub\")"
    for k in range(n, 0, -1):
        prev = v.lines[k - 1][2] if k != n else v.lines[k - 1][2].split(f"qf_php {mode}")[0]
        if re.match(r"^[A-Za-z_][A-Za-z0-9_]*\(\) \{", v.lines[k - 1][1]):
            break
        m = re.search(r'(?<![\w$])sub=("?\$\(qf_copy \S+ [^)]*\)"?|\S*)', prev)
        if m:
            return None if m.group(1).startswith('"$(qf_copy ') else f"line {k}: the copy qf_php {mode} reads is not qf_copy's"
    return f"line {n}: no qf_copy before qf_php {mode} in its function"


def k6(v):
    bad, t = [], v.t
    php, php_at = _qf_php(t)
    if php is None:
        return [("K6", "QF_PHP is not found")]
    modes = _modes(php)
    # every new MigrationRunner( in the script sits in QF_PHP
    mr_at = [m.start() for m in re.finditer(r"new MigrationRunner\(", t)
             if (t.count("\n", 0, m.start()) + 1) not in v.skipped and v.cls_at(m.start()) != "X"]
    outside = [p for p in mr_at if not (php_at <= p < php_at + len(php))]
    if outside:
        bad.append(("K6", f"{len(outside)} new MigrationRunner( outside QF_PHP"))
    mr_modes = sorted(name for name, body in modes.items() if any("new MigrationRunner(" in l for l in _php_code(body)))
    if mr_modes != CFG["mr_modes"]:
        bad.append(("K6", f"the modes running a MigrationRunner are {mr_modes}, not {CFG['mr_modes']} — trial, neg and 093's "
                          "own negative control (RD5; neg092 stays retired)"))
    for name in mr_modes:
        code = _php_code(modes[name])
        if "[$root, $dir] = $a;" not in [l.strip() for l in code]:
            bad.append(("K6", f"mode {name}: its arguments are not ROOT DIR"))
        ps = [l.strip() for l in code if re.match(r"\s*\$p\s*=", l)]
        if ps != ["$p = $rw($dir . '/plugin.sqlite3');"]:
            bad.append(("K6", f"mode {name}: its database is not DIR's copy alone ({ps[:3]})"))
        for l in code:
            for m in re.finditer(r"new MigrationRunner\(([^,]*),", l):
                if m.group(1).strip() != "$p":
                    bad.append(("K6", f"mode {name}: a MigrationRunner on {m.group(1).strip()}, not DIR's copy"))
    # every write of wa_no_ai's rows or shape: INSERT and ALTER in one mode that refuses a path outside the run's /tmp;
    # DROP and CREATE only in a mode above
    wr = {}
    for name, body in modes.items():
        for l in _php_code(body):
            for m in re.finditer(r"(?i)\b(insert(?:\s+or\s+\w+)?\s+into|alter\s+table|drop\s+table(?:\s+if\s+exists)?|"
                                 r"create\s+table(?:\s+if\s+not\s+exists)?|update|delete\s+from|replace\s+into)\s+\"?wa_no_ai\b", l):
                wr.setdefault(name, []).append(m.group(1).split()[0].upper())
    for n, raw, code in v.code_lines():
        if re.search(r"(?i)\b(insert\s+into|alter\s+table|drop\s+table|create\s+table|update|delete\s+from)\s+\"?wa_no_ai\b", code):
            off = sum(len(r) + 1 for _, r, _ in v.lines[:n - 1])
            if not (php_at <= off < php_at + len(php)):
                bad.append(("K6", f"line {n}: wa_no_ai written outside QF_PHP"))
    ia = sorted(name for name, ks in wr.items() if any(k in ("INSERT", "ALTER") for k in ks))
    if ia != ["na"]:
        bad.append(("K6", f"wa_no_ai's INSERT and ALTER sit in {ia}, not in one mode, na"))
    for name, ks in wr.items():
        if name != "na" and name not in mr_modes:
            bad.append(("K6", f"mode {name} writes wa_no_ai ({', '.join(sorted(set(ks)))}) and is not checked to run on a copy"))
    if "na" in modes:
        code = [l.strip() for l in _php_code(modes["na"])]
        if len(code) < 3 or not code[1].startswith("[$root, $dir, $s1, $s2] = ") or code[2] != NA_REFUSAL:
            bad.append(("K6", "mode na's first statement does not refuse a path outside the run's /tmp"))
        body = "\n".join(code)
        if "$w = $dir . '/na-throwaway.sqlite3';" not in body or "$q = $rw($w);" not in body or \
                "foreach (['', '-wal', '-shm', '-journal'] as $sfx) @unlink($w . $sfx);" not in body or \
                re.search(r"\$(?!q\b)\w+->(?:prepare|exec)\(\s*[\"'](?:INSERT INTO|ALTER TABLE) wa_no_ai", body):
            bad.append(("K6", "mode na's INSERT and ALTER are not on its throwaway copy inside DIR, removed again"))
    else:
        bad.append(("K6", "mode na is not found"))
    for name in CFG["new_modes"]:
        if name not in modes:
            bad.append(("K6", f"mode {name} is not found"))
            continue
        code = _php_code(modes[name])
        if any("new MigrationRunner(" in l for l in code):
            bad.append(("K6", f"mode {name} runs a MigrationRunner — Parts E, V, U, FW and O15's readings apply no migration"))
        if any(re.search(r"\bCrmApiClient\b", l) for l in code):
            bad.append(("K6", f"mode {name} constructs a CrmApiClient — Parts E, V, U, FW and O15's readings add no uCRM "
                              "request (RD28)"))
        if any("$rw(" in l for l in code):
            bad.append(("K6", f"mode {name} opens a book read-write — its readings open one read-only, on a copy"))
    for n, raw, code in v.code_lines():
        for m in CFG["k6_rx"].finditer(code):
            bad.append(("K6", f"line {n}: {m.group(1)} in the code — 092's negative control, retired (ctx['mg109'])"))
    # the shell side: each mode above, and na, called only with a copy made by qf_copy; QF_PHP run only by qf_php, on
    # standard input (partFW's C19: over the kernel's limit on one argument, php -r cannot carry it — partZ's Z35)
    if len([1 for _, _, code in v.code_lines() if re.search(r"\$\{?QF_PHP\b", code)]) != 1 or \
            not re.search(r"(?m)^qf_php\(\) \{ \{ printf '<\?php\\n%s\\n' \"\$QF_PHP\" \| docker exec -i -u \"\$DB_OWNER\" \"\$CONTAINER\" "
                          r"php [^\n]*-- \"\$@\"; \} 2>/dev/null; \}", t):
        bad.append(("K6", "QF_PHP is run other than by qf_php alone"))
    for name in mr_modes + ["na"]:
        calls = [n for n, raw, code in v.code_lines() if re.search(rf"\bqf_php {name}\b", code)]
        if not calls:
            bad.append(("K6", f"qf_php {name} is never called"))
        for n in calls:
            e = _call_dir_ok(v, n, name)
            if e:
                bad.append(("K6", e))
    return bad


# ── K7 — no construct that can hide a run (§T.14, review 2 of the derived script). K1's and K5's readers recognise a
#    tool by its name; a name built by a glob, a variable, an indirect expansion, a string handed to a shell or an eval
#    would pass them. None of these constructs is in the script, so each is refused outright, with one named exception:
#    the documented put-back, bash "$REPO/scripts/deploy-hybrid.sh". A name assembled by concatenation stays beyond any
#    text check; the rehearsal runs the script (§T.11) ──
HIDERS = [   # (review 3) each found anywhere in code, not anchored to a line's start
    (re.compile(r"(?<![\w$./>:-])eval\b"), "eval"),
    (re.compile(r"(?<![\w$./>:-])source\s+[\"$/]"), "a file sourced"),
    # (review 5) a shell reading a script from standard input, a pipe or <( … ), and a shell's -c string, are judged on
    # the tokenizer's programs (Tok.record), not by a pattern that cannot tell a program from an argument
    (re.compile(r"\$\{!"), "an indirect expansion ${!…}"),
    (re.compile(r"\b(?:sh|bash|dash|zsh)\s+-c\s+[\"$]"), "a shell given an expanding command string"),
    (re.compile(r"(?:tools|scripts)/[^\s\"';|&)]*[*?\[]"), "a glob in a tools/ or scripts/ path"),
    (re.compile(r"(?:tools|scripts)/[\"']?\$"), "a file name under tools/ or scripts/ held in a variable"),
    (re.compile(r"\bprintf\s+-v"), "printf -v"),
    (re.compile(r"\bcall_user_func(?:_array)?\b"), "call_user_func"),
    (re.compile(r"[\"'](?:saveOverrides|writeKycFile)[\"']"), "a writer named as a string"),
    (re.compile(r"->save\(\s*\$"), "a ->save( whose file name is a variable"),
    (re.compile(r"\bphp\s+-f\b"), "php -f"),
    (re.compile(r"(?<![\w./-])(?:bash|sh)\s+[\"']?\$"), "a script run from a variable path"),
]
# the dot form of sourcing, on unquoted shell code alone: in PHP (heredocs, quoted strings) "." is concatenation
DOT = re.compile(r"(?:^\s*|[;&|({]\s*|\b(?:then|do|else)\s+|\)\s+)\.\s+[\"$/]")
RUN_OK = 'bash "$REPO/scripts/deploy-hybrid.sh"'
# inside a shell's literal -c string: sourcing or eval as a command, or another shell reading a pipe or a redirection
SHC_IN = re.compile(r"(?:^|[;&|({\n!]|\b(?:then|do|else|if|while|until|elif|command|builtin|exec|time)\b)\s*(?:\.|source|eval)(?:\s|$)"
                    r"|\|\s*(?:\S*/)?(?:sh|bash|dash|zsh)\b(?!\s+-[nc]\b)"
                    r"|(?:^|[;&|({\n]\s*)(?:\S*/)?(?:sh|bash|dash|zsh)(?:\s+-\S+)*\s*<")


def k7(v):
    bad = []
    for n, raw, code in v.code_lines():
        for rx, what in HIDERS:
            for m in rx.finditer(code):
                if what == "a script run from a variable path" and code.startswith(RUN_OK, m.start()) \
                        and code[m.start() + len(RUN_OK):m.start() + len(RUN_OK) + 1] in ("", " ", "\t", ";", "|", "&", ")"):
                    continue   # the documented put-back, as a whole word (review 3)
                bad.append(("K7", f"line {n}: {what} in code ({raw.strip()[:80]})"))
        if DOT.search(v.shell[n]):
            bad.append(("K7", f"line {n}: a file sourced in code ({raw.strip()[:80]})"))
    # (review 4) the tokenizer's command words, quotes removed: eval, source and . whatever follows, after command,
    # builtin, exec, nohup or env too; exec redirecting the script's own output
    # (review 5) exec anywhere in the prefix chain (command exec too); the shell programs' findings from Tok.record
    for at, eff, execf, out, hits in v.cmdwords:
        found = list(hits)
        if eff in ("eval", "source", "."):
            found.append("eval, source or . run as a command")
        if execf and out:
            found.append("exec redirecting the script's output")
        # the line is counted only for a finding: 10,000 commands, each a scan of the text, cost seconds
        for what in found:
            n = v.t.count("\n", 0, at) + 1
            bad.append(("K7", f"line {n}: {what} in code ({v.lines[n - 1][1].strip()[:80]})"))
    return bad


# ── keep_check, what the parts hand over (ctx) and Git give, and the controls ──
def keep_check(t):
    try:
        v = View(t)
    except ParseError as e:
        return [("PARSE", str(e))]
    return k1(v) + k2(v) + k3(v) + k4(v) + k4b(v) + k5(v) + k5b(v) + k5c(v) + k6(v) + k7(v)


def _hide(s):
    """a message with K5b's names and amounts withheld: a failure is printed, a product name or an amount never (RD24)"""
    for _, name in CFG.get("names", ()):
        s = re.sub(re.escape(name), "<a name withheld>", s, flags=re.I)
    for _, _, lit in CFG.get("amounts", ()):
        s = s.replace(lit, "<an amount withheld>")
    return s


def _forms(ctx):
    """K5's known forms, one per display variable, built here from the keys and values the parts hand over"""
    dv, rb = ctx["dv109"], ctx["rb109"]
    f = {}
    for k, var in dv["off"].items():
        f[var] = _owner(k, "0", "setoff")
    for k in rb["qf"]:
        f[dv["off"][k].replace("_OFF_CMD", "_ON_CMD")] = _owner(k, "1", "seton")
    for k, var in dv["on"].items():
        f[var] = _owner(k, "1", "seton")
    for k, var in rb["dv_repair"].items():
        f[var] = _repair(k)
    o15 = [x for x in dv["vars"] if f"--key {O15_KEY} " in dv["rhs"].get(x, "")]
    clear = list(ctx["fw"]["display_vars"])
    sets = [x for x in o15 if x not in clear]
    if len(clear) != 1 or clear[0] not in o15 or len(sets) != 1:
        raise SystemExit("KEEP CHECK CONTROL (K5): O15's two display variables are not partFW's clear and one set")
    f[clear[0]] = _clear(O15_KEY)
    f[sets[0]] = _owner(O15_KEY, ",".join(str(i) for i in ctx["o15_ids"]), "set")
    for p, keys in enumerate(dv["kb_only"], 1):
        f[f"KB{p}_DRY_CMD"], f[f"KB{p}_CMD"] = _seed(keys, p, True), _seed(keys, p, False)
    for x in dv["top"]:
        f[x] = HEADER_FORM
    return f, sets[0]


def _k5b_inputs(ctx):
    """K5b's names and amounts, read off Git; O15's ids from ctx — nothing of them typed here, none shown"""
    repo, pin, plugin, dev, src = ctx["repo"], ctx["pin_full"], ctx["plugin"], ctx["dev"], ctx["src_text"]
    cat = json.loads(git(repo, "show", f"{pin}:{plugin}/assets/shop/catalogue.json").decode())
    kinds = {"fee": "fee product's name", "withheld": "withheld product's name", "kit": "kit's plan"}
    names = []
    for it in cat.get("items", []):
        if not isinstance(it, dict) or it.get("kind") not in kinds:
            continue
        vals = [it.get("plan")] if it["kind"] == "kit" else [it.get("name")] + list(it.get("match") or [])
        for s in vals:
            if isinstance(s, str) and s.strip() and (kinds[it["kind"]], s.strip().lower()) not in names:
                names.append((kinds[it["kind"]], s.strip().lower()))
    show = lambda f: git(dev, "show", f"HEAD:{f}").decode()
    d81 = show(DESIGN81)
    sl = src.lower()
    if {k for k, _ in names} != set(kinds.values()) or any(s in sl for _, s in names) \
            or not any(s in d81.lower() for k, s in names if k != kinds["kit"]):
        raise SystemExit("KEEP CHECK CONTROL (K5b): the pin's catalogue gives no fee, withheld product or kit plan, 5.18.108's "
                         "script names one, or root docs/81 names none of its products — the two lists do not agree")
    d77 = show(DESIGN77)
    i = d77.find("\n### QF.16 ")
    j = d77.find("\n### ", i + 1)
    qf16 = COMMA.findall(d77[i:j]) if 0 <= i < j else []
    od = UGX.findall(show(DECISIONS))
    more = UGX.findall(show(DESIGN80)) + UGX.findall(d81)
    if not qf16 or not od or not more:
        raise SystemExit("KEEP CHECK CONTROL (K5b): root docs/77 §QF.16, the owner's decisions or root docs/80 gives no amount")
    amounts = []
    for a in sorted(set(qf16) | set(od) | set(more)):
        amounts.append((re.compile(r"(?<![0-9,])" + re.escape(a) + r"(?![0-9])"), "with its commas", a))
        if len(a.replace(",", "")) >= 6:
            amounts.append((re.compile(r"(?<![0-9,])" + re.escape(a.replace(",", "")) + r"(?![0-9])"), "without its commas", a.replace(",", "")))
    if any(rx.search(src) for rx, _, _ in amounts):
        raise SystemExit("KEEP CHECK CONTROL (K5b): 5.18.108's script carries an amount of the design records")
    plain = [a.replace(",", "") for a in od if len(a.replace(",", "")) >= 6]
    safe = [(k, s) for k, s in names if re.fullmatch(r"[a-z0-9 ()+.,-]+", s)]
    pick = {k: [s for k2, s in safe if k2 == k] for k in kinds.values()}
    if not plain or not all(pick.values()):
        raise SystemExit("KEEP CHECK CONTROL (K5b): no plain amount or no name to plant in its weakened copies")
    a, b = (str(i) for i in ctx["o15_ids"])
    if ctx["dv109"]["o15_value"] != f"{a},{b}" or ctx["fw"]["o15_ids_line"] != f'FW_O15_IDS="{a},{b}"':
        raise SystemExit("KEEP CHECK CONTROL (K5b): partDV's or partFW's O15 ids are not ctx['o15_ids']")
    bad_in = ctx["evu"]["sc_inputs"]["ids_bad"]
    return dict(names=names, amounts=amounts, k5b_fee=pick[kinds["fee"]][0], k5b_wh=pick[kinds["withheld"]][0],
                k5b_plan=pick[kinds["kit"]][0], k5b_comma=qf16[0], k5b_plain=plain[0], o15_ids=(a, b),
                o15_pair=re.compile(rf"(?<![\d,])(?:{a},\s?{b}|{b},\s?{a})(?![\d,])"), o15_line=ctx["fw"]["o15_ids_line"],
                ids_bad_text=bad_in, ids_bad=re.compile(r"(?<![\w,])" + re.escape(bad_in) + r"(?![\w,])"))


def _configure(ctx):
    """Every constant the rules read, from what the parts hand over (ctx) and from Git; none typed again here"""
    dv, rb, evu, fw, mg = ctx["dv109"], ctx["rb109"], ctx["evu"], ctx["fw"], ctx["mg109"]
    repo, pin, base, plugin = ctx["repo"], ctx["pin_full"], ctx["base_full"], ctx["plugin"]
    DISPLAY_VARS[:] = list(dv["vars"])
    if sorted(DISPLAY_VARS) != sorted(partDV.PRINTED_BY) or len(set(DISPLAY_VARS)) != len(DISPLAY_VARS):
        raise SystemExit("KEEP CHECK: ctx['dv109']['vars'] is not partDV's table of display variables, each once")
    if list(dv["retired"]) != list(partDV.RETIRED) + list(partDV.RETIRED_107) or set(dv["retired"]) & set(DISPLAY_VARS):
        raise SystemExit("KEEP CHECK: the retired display variables are not partDV's")
    if dv["cut"] != CUT or partDV.CUT != CUT or any(partDV.REPAIR_RHS.replace("__KEY__", k) != _repair(k) for k in rb["evu"]):
        raise SystemExit("KEEP CHECK CONTROL (K5): RD36's filter or the repair's form is not the one partDV writes")
    flags = lambda c: re.findall(r"(?m)^    '([a-z0-9_]+)' => \['(?:bool|text|number)',",
                                 git(repo, "show", f"{c}:{plugin}/tools/set_config.php").decode())
    kp, kb = flags(pin), flags(base)
    new = [k for k in kp if k not in kb]
    e4 = [k for k in new if k not in rb["evu"] and k != O15_KEY]
    if len(set(kp)) != len(kp) or not set(rb["evu"]) < set(new) or O15_KEY not in new or len(e4) != 4 \
            or not set(rb["qf"]) <= set(kb) & set(kp) or list(rb["qf"]) != list(CARRIED_SWITCHES[1::-1]) \
            or set(dv["off"]) != set(rb["qf"]) | set(rb["evu"]) or set(dv["on"]) != set(rb["evu"]) or rb["dv_off"] != dv["off"]:
        raise SystemExit("KEEP CHECK CONTROL (K1): the eight keys the pin's set_config adds are not Parts E, V and U's "
                         "switches, Part E's four settings and ai_plan_exclude_ids, or the parts name other switches")
    keys = list(dict.fromkeys(list(CARRIED_SWITCHES) + list(rb["evu"]) + e4 + [O15_KEY]))
    site, folder = evu["sc_run_site"], evu["sc_folder"]
    if 'DN_DATA_DIR="$d"' not in site or 'DN_VAULT_FILE="$d/vault.json"' not in site or site.count("tools/set_config.php") != 1 \
            or not SC_VAR_KEY.search(site) or not folder.startswith("/tmp/dnb-$EXPECTED_VERSION-"):
        raise SystemExit("KEEP CHECK CONTROL (K1): SC-CA1's run site is not the installed set_config on a throwaway folder "
                         "of its own under the run's /tmp, its key a variable")
    forms, o15_set = _forms(ctx)
    if sorted(forms) != sorted(DISPLAY_VARS):
        raise SystemExit("KEEP CHECK CONTROL (K5): the known forms built here are not for partDV's variables, one each")
    for x in DISPLAY_VARS:
        r = forms[x]
        if r != dv["rhs"].get(x):
            raise SystemExit(f"KEEP CHECK CONTROL (K5): {x}'s known form, built here, is not partDV's right-hand side")
        if not r or ("tools/set_config.php" in r and (r.count(CUT) != 1 or not FILTERED.search(r))):
            raise SystemExit(f"KEEP CHECK CONTROL (K5): {x}'s known form is empty or names set_config without RD36's filter")
    if sorted(x for x in forms if "tools/set_config.php" in forms[x]) != sorted(dv["set_config"]):
        raise SystemExit("KEEP CHECK CONTROL (K5): the variables naming set_config are not partDV's")
    steps = {}
    for s in ctx["h_steps"]:
        m = re.fullmatch(r'  echo "      \$([A-Z0-9_]+)"', s)
        if not m or m.group(1) in steps or m.group(1) not in DISPLAY_VARS:
            raise SystemExit(f"KEEP CHECK CONTROL: partH's owner step {s.strip()[:60]!r} is not a display variable printed alone")
        steps[m.group(1)] = s
    if not set(dv["qf_on"]) <= set(steps):
        raise SystemExit("KEEP CHECK CONTROL: partH's owner steps do not print Part QF's on pair")
    ma = ctx["mig_added"]
    ma = [ma] if isinstance(ma, str) else list(ma)
    added = os.path.basename(ma[0]) if len(ma) == 1 else ""
    rows = re.findall(r"SELECT '" + re.escape(added) + r"', (\d+),", git(repo, "show", f"{pin}:{plugin}/{ma[0]}").decode())
    bl = sorted(p for p in git(repo, "ls-tree", "--name-only", f"{base}:{plugin}/migrations/").decode().split() if p.endswith(".sql"))
    if len(ma) != 1 or len(rows) != 1 or not bl or added in bl or mg["md5"] != md5_at(repo, pin, f"{plugin}/{ma[0]}") \
            or not {"lk_mg_g1", "loose either"} <= set(mg["revived"]) or not {"neg093", "db_mig109"} <= set(mg["new"]):
        raise SystemExit("KEEP CHECK CONTROL (K4b): 093 is not the one migration added, with its _schema_checks row and md5, "
                         "or partMG's revived and new names are not lk_mg_g1, loose either, neg093 and db_mig109")
    k6r = [x for x in mg["retired"] if "neg092" in x.lower()]
    k4r = [x for x in mg["retired"] if x not in k6r]
    if not k4r or not k6r:
        raise SystemExit("KEEP CHECK CONTROL (K4b, K6): partMG's retired names hold no ledger rule or no neg092")
    alt = "|".join(sorted(map(re.escape, DISPLAY_VARS), key=len, reverse=True))
    ralt = "|".join(sorted(map(re.escape, dv["retired"]), key=len, reverse=True))
    CFG.clear()
    CFG.update(keys=keys, act=_acts(keys), e4=e4, qf=list(rb["qf"]), evu_sw=list(rb["evu"]), sc_site=site, sc_folder=folder,
               sc_keys=set(e4) | {O15_KEY, rb["qf"][0]}, forms=forms, o15_set=o15_set, o15_clear=fw["display_vars"][0],
               steps=steps, qf_on=list(dv["qf_on"]), retired=list(dv["retired"]), top=list(dv["top"]),
               rb_off=dict(rb["dv_off"]), rb_repair=dict(rb["dv_repair"]), on=dict(dv["on"]),
               kb=[(f"KB{p}_DRY_CMD", f"KB{p}_CMD") for p in range(1, len(dv["kb_only"]) + 1)],
               sc_row=f"{added}:{rows[0]}", sc_name=added, sc_n=int(rows[0]), n_added=len(ma),
               lasts=[("MIG107", bl[-1], md5_at(repo, base, f"{plugin}/migrations/{bl[-1]}")), ("MIG109", added, mg["md5"])],
               k4b_rx=re.compile(r"(?<![\w-])(" + "|".join(map(re.escape, k4r)) + r")(?![\w])"),
               k6_rx=re.compile(r"(?<![\w-])(" + "|".join(map(re.escape, k6r)) + r")(?![\w])"),
               mr_modes=sorted(["trial", "neg"] + [x for x in mg["new"] if re.fullmatch(r"neg\d+", x)]),
               evu_modes=list(evu["modes"]), fw_modes=list(fw["modes"]), new_modes=list(evu["modes"]) + list(fw["modes"]),
               dv_any=re.compile(alt), dv_exp=re.compile(r"\$\{?(" + alt + r")\b"),
               retired_rx=re.compile(r"\b(" + ralt + r")\b"), k4b_first=k4r[0], k6_first=k6r[-1])
    CFG.update(_k5b_inputs(ctx))


RULES = ("K1", "K2", "K3", "K4", "K4b", "K5", "K5b", "K5c", "K6", "K7")
# each reason 5.18.109 adds, proved by a weakened copy of its own: a fragment of the message that copy must draw
NEED = ("outside its closed set", "called other than from sc_after", "through a variable outside SC-CA1's one run site",
        "SC-CA1's throwaway set_config run found", "SC-CA1's data folder", "without RD36's filter", "is empty",
        "rb_var called outside display text", "does not hold its command", "is assigned 2 times", "fee product's name",
        "withheld product's name", "kit's plan", "an amount of the design records", "O15's ids are in the text",
        "SC-CA1's refused input", "in printed text", "anywhere in the text", "runs a MigrationRunner",
        "constructs a CrmApiClient", "opens a book read-write", "the modes running a MigrationRunner are",
        "qf_php neg093 is not given a copy", "092's negative control, retired", "does not accept exactly the one row",
        "verdicts are not the exact equality", "lk_mg_g1 does not read", "MIG109_SC is not defined", "MG_G1 is not written",
        "db_judge does not judge", "db_mig109's applied rule", "db_judge is called", "does not go through lk_rows_judge",
        "retired with 092's first apply", "writer(s) in the code besides the three exceptions")


def run(doc, ctx):
    _configure(ctx)
    kb = keep_check(doc.t)
    if kb:
        raise SystemExit(_hide(f"KEEP CHECK: {len(kb)} refusal(s): " + "; ".join(f"{a}: {b}" for a, b in kb)))
    t = doc.t
    v0 = View(t)
    n_ctl, n_pass, proved, said, multi, fails = [0], [0], set(), set(), [], []

    def kweak(old, new, rule, expect, also=()):
        """a weakened copy: refused by exactly RULE and the rules named in ALSO, and by RULE for its own reason — one of
        RULE's messages holds EXPECT (review 2); every failure is kept and all are reported together at the end"""
        what = new[len(os.path.commonprefix([old, new])):].strip()[:90] or old.strip()[:90]
        if doc.t.count(old) != 1:
            fails.append(f"KEEP CHECK CONTROL ({what}): its anchor is found {doc.t.count(old)} times: {old[:100]!r}")
            return
        got = keep_check(doc.t.replace(old, new))
        tags, want = sorted({a for a, _ in got}), sorted({rule, *also})
        if tags != want:
            fails.append(f"KEEP CHECK CONTROL ({what}): refused for {tags or 'nothing'}, not for exactly {want}: "
                         f"{[m[:160] for _, m in got[:3]]}")
        elif not any(expect in m for a, m in got if a == rule):
            fails.append(f"KEEP CHECK CONTROL ({what}): refused, but not by {rule} for its own reason ({expect!r}): "
                         f"{[m[:160] for _, m in got[:3]]}")
        else:
            proved.add(rule)
            said.add(expect)
            n_ctl[0] += 1
            if also:
                multi.append((what, want))

    def kpass(old, new, what):
        """a shape a derivation may need: judged, and refused by no rule"""
        got = keep_check(doc.t.replace(old, new)) if doc.t.count(old) == 1 else [("ANCHOR", old[:80])]
        if got:
            fails.append(f"KEEP CHECK PASS CONTROL ({what}): refused: {[m[:160] for _, m in got[:3]]}")
        else:
            n_pass[0] += 1

    def one(prefix, what):
        """the one line of the result that starts with prefix"""
        ls = [l for l in t.split("\n") if l.startswith(prefix)]
        if len(ls) != 1:
            raise SystemExit(f"KEEP CHECK CONTROL ({what}): {len(ls)} line(s) start {prefix[:60]!r}, not one")
        return ls[0]

    # (RD29) the act clauses meet keys written in the result's display text alone: owner_cmds' printed commands, every
    # line of it naming a key after --key — their exemption is that they are display text, proved here, never a list
    acts = [(m.start(), m.end()) for rx in CFG["act"] for m in rx.finditer(t)]
    if not acts or any(set(v0.mask[a:b]) != {ord("D")} for a, b in acts):
        raise SystemExit(f"KEEP CHECK CONTROL (K1): the act clauses meet {len(acts)} key write(s) in the result's text, not "
                         "each one display text (RD29)")
    oc = _func_lines(v0, "owner_cmds")
    named = {x for x, r in CFG["forms"].items() if re.search(r"--key [a-z_]+ ", r)}
    oc_named = {n for n, raw, _ in v0.lines if n in oc and re.match(r"\s*([A-Z0-9_]+)=", raw)
                and re.match(r"\s*([A-Z0-9_]+)=", raw).group(1) in named}
    if len(oc_named) != len(named) or not oc_named <= {t.count("\n", 0, a) + 1 for a, _ in acts}:
        raise SystemExit("KEEP CHECK CONTROL (K1): owner_cmds' lines naming a key after --key are not each met by the act "
                         "clause, as display text — their exemption would be unproved")
    RB0 = one("  cih_main || note \"LK-RB0 the run's folder", "rb_pre109's cih_main line") + "\n"
    if ctx["src_text"].count(RB0) != 1 or t[:t.index(RB0)].count("\n") + 1 not in _func_lines(v0, "rb_pre109"):
        raise SystemExit("KEEP CHECK CONTROL: rb_pre109's cih_main line is not 5.18.108's byte for byte, or not in "
                         "rb_pre109's body — the weakened copies inserted after it would test another place")

    def ins(line):   # a line inserted in code, after rb_pre109's cih_main line
        return RB0 + "  " + line + "\n"

    def kins(line, rule, expect, also=()):
        kweak(RB0, ins(line), rule, expect, also)

    LIVE = 'docker exec -u "$DB_OWNER" -e DN_DATA_DIR="$PDD_IN" "$CONTAINER"'
    W5 = "writer(s) in the code besides the three exceptions"
    N5 = "set_config.php named in code outside its readers"
    qf, evu, e4, off, rep = CFG["qf"], CFG["evu_sw"], CFG["e4"], CFG["rb_off"], CFG["rb_repair"]
    FO, EO = off[qf[0]], off[qf[1]]   # Part QF's off pair, by key (partR's rb_var map)
    FN, UN = (off[k].replace("_OFF_CMD", "_ON_CMD") for k in (qf[1], qf[0]))   # its on pair by name, fees first (partH)
    ER, CR, FW = rep[evu[0]], rep[evu[2]], CFG["top"][0]
    if [FN, UN] != CFG["qf_on"] or not {FN, UN} <= set(CFG["steps"]):
        raise SystemExit("KEEP CHECK CONTROL: Part QF's on pair, selected by name, is not partDV's and partH's")
    modes = _modes(_qf_php(t)[0])
    ex, wb = CFG["evu_modes"]
    fwm = CFG["fw_modes"][0]
    SITE = [l for l in t.split("\n") if CFG["sc_site"] in l]
    if len(SITE) != 1:
        raise SystemExit(f"KEEP CHECK CONTROL (K1): SC-CA1's run site found on {len(SITE)} lines, not one")
    SITE, SCA = SITE[0], 'sc_after() {\n  local inst="$1" w o rc\n'
    V1E = 'and put none of Parts E, V and U in force"; if do_rollback; then QCV1_RB=ok'

    # K1: the clear call, the tool's verbs, the wrapper, $QF_TOOL, the tool named in code, the drain (carried); keys
    # written in a settings write, through a glob, piped into a shell; SC-CA1's callers and its one run site (RD15)
    kweak("  qf_keep_and_baseline\n", "  qf_clear_and_baseline\n  qf_keep_and_baseline\n", "K1", "a clear call")
    for line, e, also in (
            ('sub="$(qf_copy rbx "$P3B_PIN")" && qf_tool "$sub" status', "the switch tool runs status", ()),
            ('( cd "$REPO" && bash "$QF_WRAPPER" show )', "the wrapper outside display text", ("K7",)),
            (f'{LIVE} php "$IN_CONTAINER/$QF_TOOL" erase', "$QF_TOOL in code", ()),
            ('T="$IN_CONTAINER/tools/sales_followup.php"', "the switch tool named in code outside its readers", ()),
            (f"dxo php -r 'require \"/x/lib/PluginConfig.php\"; PluginConfig::saveOverrides(\"/x\", [\"{qf[0]}\" => \"1\"]);'",
             f"the key {qf[0]} named in a settings write", ("K5",)),
            (f"dxo php -r 'require \"/x/lib/KycService.php\"; KycService::writeKycFile(\"/x\", [\"{evu[1]}\" => \"1\"]);'",
             f"the key {evu[1]} named in a settings write", ("K5",)),
            (f'for f in "$IN_CONTAINER"/tools/sales_f*.php; do {LIVE} php "$f" set ai_burst_merge_enabled 0; done',
             "the key ai_burst_merge_enabled set by a tool's verb", ("K7",)),
            (f'for f in "$IN_CONTAINER"/tools/set_c*.php; do {LIVE} php "$f" --key {e4[0]} --value 0; done',
             f"the key {e4[0]} given to set_config's --key", ("K7",)),
            (f'echo "      off {evu[2]}" | sh', f"the key {evu[2]} set by a tool's verb outside display text", ("K7",)),
            ('bash "$REPO/scripts/sales-followup.sh" --check burst-drain >/dev/null', "burst-drain in code", ("K7",)),
            ('o="$(qf_php rbx "$PDD_IN" burst-drain)"', "burst-drain in code", ()),
            ('sub="$(qf_copy rbx "$P3B_PIN")" && o="$(qf_tool "$sub" --check burst-drain)"', "burst-drain in code", ()),
            (f'o="$(sc_run "$CIH_BASE/code" {e4[0]} x)"', "called other than from sc_after", ()),
            (SITE.strip(), "through a variable outside SC-CA1's one run site", ("K5",))):
        kins(line, "K1", e, also)
    X = f'{LIVE} php "$IN_CONTAINER/tools/x.php"'
    hows = (("--key {} --value 1", 1), ("on {}", 0), ("off {}", 0), ("--key={} --value=0", 1), ("skip {}", 0), ("set {} 1", 0),
            ("erase {}", 0))
    for k, key in enumerate(CFG["keys"]):   # (RD29) each of the thirteen, given to a tool no other rule knows
        how, said_as = hows[k % len(hows)]
        kins(f"{X} {how.format(key)}", "K1", f"the key {key} {ACT_SAYS[said_as]} outside display text")
    kweak(SCA, SCA + f'  w="$(sc_no "$inst" {evu[0]} 1 "x")"\n', "K1", "outside its closed set")
    kweak(SCA, SCA + '  for k in a b; do w="$(sc_no "$inst" "$k" 1 "x")"; done\n', "K1", "called other than from sc_after")
    # K2, K3, K4 (carried; K3 on V1's line as partR writes it for 5.18.109)
    ca1 = [l for l in t.split("\n") if re.match(r"  lk_ca1\b", l)]
    if len(ca1) != 1:
        raise SystemExit(f"KEEP CHECK CONTROL: the LK-CA1 call line found {len(ca1)} times")
    kweak(ca1[0] + "\n", "", "K2", "LK-CA1 is not called once from qf_after")
    kweak(V1E, V1E.replace("; if do_rollback", "; qf_rb1; if do_rollback"), "K3", "V1 runs QF-RB1 or the switch tool")
    kweak(V1E, V1E.replace("; if do_rollback", '; sub="$(qf_copy v1x "$P3B_PIN")" && qf_tool "$sub" show >/dev/null; if do_rollback'),
          "K3", "V1 runs QF-RB1 or the switch tool")
    kweak("$cnt('quote_followup_state', \" WHERE k NOT LIKE 'list_last:%'\")", "$cnt('quote_followup_state')", "K4",
          "never-fell count is not taken over its rows")
    # K4b (RD5, RD27): the one-row branch, lk_mg_g1, the state file, db_judge, db_mig109, the calls, LK-RB1
    ONE = one("  " + K4B_ONE, "the one-row acceptance")
    EL = one("  " + K4B_FAIL, "the one-row branch's FAIL")
    ST = one("  printf 'MG_G1=%s\\n", "the state file's MG_G1 line") + "\n"
    for old, new, e in (
            (ONE, ONE.replace(K4B_CMP, '[ -n "$sca" ]'), "does not accept exactly the one row"),
            (ONE + "\n", "", "does not accept exactly the one row"),
            (ONE, ONE.replace('[ "$(lk_mg_g1)" = "absent" ] && ', ""), "does not accept exactly the one row"),
            (EL, EL.replace("  else bad ", "  else note ", 1), "verdicts are not the exact equality"),
            ('rollback) case "${DBS_A:-}" in *" ledger="*":$MIG107_LAST:"*) printf absent ;; *" ledger="*":$MIG109_LAST:"*) '
             'printf present ;; esac ;; ', "", "lk_mg_g1 does not read"),
            ("after) sed -n 's/^MG_G1=//p' \"$STATE\" 2>/dev/null | tail -n1 ;; ", "", "lk_mg_g1 does not read"),
            (f'MIG109_SC="{CFG["sc_row"]}"\n', f'MIG109_SC="{CFG["sc_name"]}:{CFG["sc_n"] + 1}"\n', "MIG109_SC is not defined"),
            (ST, "  printf 'QF_COPY_UNIX=%s\\n' \"${QF_COPY_UNIX:-}\" >> \"$STATE\"\n", "MG_G1 is not written"),
            (DBJ_MG, 'local mg="same"; [ "$bl" = "$nl" ] || mg="other"', "db_judge does not judge"),
            (DBJ_CASE, DBJ_CASE.replace('*) mg="other" ;; esac', "*) ;; esac"), "db_judge does not judge"),
            (DBM_RULE, DBM_RULE.replace(' && [ "$nr" = "$((br + MIG109_N))" ]', ""), "db_mig109's applied rule"),
            (DBJ_CALLS[2], DBJ_CALLS[2][:-len(RB_SIX) - 1], "db_judge is called"),
            (R7_SIX, R7_SIX.replace("echo applied", "echo same"), "db_judge is called"),
            (RB_SIX, RB_SIX.replace("$MIG107_LAST", "$MIG109_LAST"), "db_judge is called"),
            (DBJ_CALLS[1], DBJ_CALLS[1].replace("loose either", "loose same"), "db_judge is called"),
            ('lk_rows_judge LK-RB1 "$ref" "$o" "across the rollback"', 'note "LK-RB1 the rows not judged"',
             "does not go through lk_rows_judge"),
            (RB0, ins(f'{CFG["k4b_first"]} "$DBS_A" "$DBS_RB"'), "retired with 092's first apply")):
        kweak(old, new, "K4b", e)
    # K5: the detectors and their exceptions (carried; the seed tool and the wording script, RD37, RVS-11; rb_var)
    q6 = [l for l in t.split("\n") if "ucrm_quote_organization_id" in l and "--value disabled" in l and 'DN_DATA_DIR="$d"' in l]
    if len(q6) != 1:
        raise SystemExit(f"KEEP CHECK CONTROL (K5): Q-CA6's run found {len(q6)} times")
    kweak(q6[0], q6[0].replace('DN_DATA_DIR="$d"', 'DN_DATA_DIR="$PDD_IN"'), "K5", "Q-CA6's throwaway set_config run found 0 times")
    kweak(q6[0], q6[0] + f'; {LIVE} php "$IN_CONTAINER/tools/set_config.php" --key followup_enabled --value 0 >/dev/null', "K5", N5)
    kweak(SITE, SITE.replace('DN_DATA_DIR="$d"', 'DN_DATA_DIR="$PDD_IN"'), "K5", "SC-CA1's throwaway set_config run found 0 times",
          ("K1",))
    kweak('  d="' + CFG["sc_folder"] + '$TS-$$-$RANDOM"\n', '  d="$PDD_IN"\n', "K5", "SC-CA1's data folder")
    for line, e, also in (
            ("printf '%s' \"<?php PluginConfig::saveOverrides(\\$d, ['followup_enabled' => '0']);\" | docker exec -i \"$CONTAINER\" php",
             W5, ()),
            ("dxo php -r 'require \"/x/lib/KycService.php\"; KycService::writeKycFile(\"/x\", []);'", W5, ()),
            ("dxo php -r '$s = SqliteStore::create(\"'\"$PDD_IN\"'\"); $s->save(\"kyc_config.json\", []);'", W5, ()),
            ('bash "$REPO/scripts/sales-followup.sh" off chase', W5, ("K1", "K7")),
            (f'SC="$IN_CONTAINER/tools/set_config.php"; {LIVE} php "$SC" --key followup_enabled --value 0', N5, ()),
            (f'( grep -q . /dev/null; DEST="$IN_CONTAINER"; {LIVE} php "$DEST/tools/set_config.php" --key followup_enabled --value 0 )',
             N5, ()),
            (f'EXPECTED_CHANGED="$EXPECTED_CHANGED"; {LIVE} php "$IN_CONTAINER/tools/set_config.php" --key followup_enabled --value 0',
             N5, ()),
            ('RB_ZZ="$RB_ZZ php -f /x/tools/set_config.php -- --key followup_enabled --value 0"; docker exec "$CONTAINER" $RB_ZZ',
             N5, ("K7",)),
            ('note "RB109 $(docker exec "$CONTAINER" php "$IN_CONTAINER/tools/set_config.php" --key followup_enabled --value 0)"',
             W5, ()),
            ('//usr/bin/env docker exec "$CONTAINER" php "$IN_CONTAINER/tools/set_config.php" --key followup_enabled --value 0', N5, ()),
            (f"dxo php -r '$x = 1;\n// x'; {LIVE} php \"$IN_CONTAINER/tools/set_config.php\" --key followup_enabled --value 0", N5, ()),
            (f"{LIVE} sh -c '\n//usr/bin/env php \"$1/tools/set_config.php\" --key followup_enabled --value 0\n' _ \"$IN_CONTAINER\"",
             N5, ()),
            (f'note "x $(( $({LIVE} php "$IN_CONTAINER/tools/set_config.php" --key followup_enabled --value 0 >/dev/null; echo 0) ))"',
             W5, ()),
            (f'XX_PHP="$(cat <<PHP\n// $({LIVE} php "$IN_CONTAINER/tools/set_config.php" --key followup_enabled --value 0 >/dev/null)\nPHP\n)"',
             N5, ()),
            ('XX_PHP="$(cat <<\'PHP\'\n// nothing ?><?php KycService::writeKycFile("/x", []);\nPHP\n)"', W5, ()),
            (f'{LIVE} php "$IN_CONTAINER/tools/seed_knowledge.php" --refresh-seeded --only=X', W5, ()),
            ('( cd "$REPO" && bash scripts/fw-wording.sh )', W5, ()),
            (f'{LIVE} php "$IN_CONTAINER/x/scripts/fw-wording.php"', W5, ()),
            ('echo "      $BD_DRAIN_CMD"', "BD_DRAIN_CMD, a retired display variable", ()),
            (f"$(rb_var {qf[0]} off)", "rb_var called outside display text", ()),
            (f'x="$(rb_var {qf[1]} off)"; eval "$x"', "rb_var called outside display text", ("K7",))):
        kins(line, "K5", e, also)
    # K5: every display variable at its printing site, run instead of printed — one detector form each, in turn
    P = "printf '%s' \"${}\""
    for how_, k, new, said_how, also in (("off", qf[0], '"${}"', "as a command word", ()),
                                         ("off", qf[1], 'eval "${}"', "in eval", ("K7",)),
                                         ("off", evu[0], 'sh -c "${}"', "in sh -c or bash -c", ("K7",)),
                                         ("off", evu[1], "printf '%s' \"${}\" | sh", "in code", ("K7",)),
                                         ("off", evu[2], "printf '%s' \"${}\" > \"$OUT/x.sh\"", "in code", ()),
                                         ("repair", evu[0], 'bash -c "${}"', "in sh -c or bash -c", ("K7",)),
                                         ("repair", evu[1], "${}", "as a command word", ()),
                                         ("repair", evu[2], "printf '%s' \"${}\" | tee -a \"$OUT/x\"", "in code", ())):
        var = (off if how_ == "off" else rep)[k]
        line = f"    {how_}:{k}) " + P.format(var) + " ;;"
        kweak(line, line.replace(P.format(var), new.format(var)), "K5", f"{var} expanded {said_how}", also)
    ERL = f'echo "      ${ER}" ;;'
    kweak(ERL, ERL.replace('" ;;', '" | bash ;;'), "K5", f"{ER} expanded in code", ("K7",))
    cyc = ((lambda l, x: f'  X="${x}"; echo "      $X"', "in code", ()), (lambda l, x: f"  ${x}", "as a command word", ()),
           (lambda l, x: l + ' >> "$OUT/x"', "in code", ()), (lambda l, x: f'  eval "${x}"', "in eval", ("K7",)),
           (lambda l, x: f'  sh -c "${x}"', "in sh -c or bash -c", ("K7",)), (lambda l, x: l + " | sh", "in code", ("K7",)),
           (lambda l, x: "  { " + l.strip() + '; } | tee "$OUT/x.sh"', "in code", ()),
           (lambda l, x: l + ' &> "$OUT/x"', "in code", ()), (lambda l, x: f"  printf -vX '%s' \"${x}\"; $X", "in code", ("K7",)))
    k = 0
    for x, l in CFG["steps"].items():
        if x in (FN, UN):   # Part QF's on pair, selected by name (partH's h_steps; keepcheck108 took [0] and [1])
            f, how, also = ((lambda l, x: l + " | sh"), "in code", ("K7",)) if x == FN else \
                ((lambda l, x: f'  bash -c "${x}"'), "in sh -c or bash -c", ("K7",))
        else:
            f, how, also = cyc[k % len(cyc)]
            k += 1
        kweak(l + "\n", f(l, x) + "\n", "K5", f"{x} expanded {how}", also)
    OCL = f'            echo "      ${CFG["o15_clear"]}"\n'
    kweak(OCL, OCL[:-1] + ' > "$OUT/x.sh"\n', "K5", f"{CFG['o15_clear']} expanded in code")
    for line, x, also in ((f'echo "${FO}" | tee -a /dev/null | bash', FO, ("K7",)), (f'echo "${EO}" > "$OUT/x.sh"', EO, ()),
                          (f'{{ echo "${FO}"; }} | sh', FO, ("K7",)), (f'if true; then echo "${EO}"; fi > "$OUT/x.sh"', EO, ()),
                          (f'( echo "${FW}" ) | tee /dev/null', FW, ()), (f'while false; do echo "${FN}"; done >> "$OUT/x"', FN, ()),
                          (f'case "$MODE" in *) echo "${UN}" ;; esac > "$OUT/x"', UN, ()), (f'echo "${FO}">"$OUT/x.sh"', FO, ()),
                          (f'echo "${ER}" 1>>"$OUT/x"', ER, ()), (f'echo "${CR}" &> "$OUT/x"', CR, ()),
                          (f'echo "${EO}" &>"$OUT/x"', EO, ()), (f"printf -vX '%s' \"${ER}\"; $X", ER, ("K7",)),
                          (f'{{ echo "${FO}"; }} 2>&1 | tee "$OUT/x.sh"', FO, ()),
                          (f'{{ echo "${EO}"; }} 2>/dev/null >"$OUT/x.sh"', EO, ()),
                          (f'while false; do echo "${FN}"; done < /dev/null | tee "$OUT/x.sh"', FN, ()),
                          (f'echo "${UN}" 2>"$OUT/x.sh" >&2', UN, ()), (f'{{ echo "${ER}" >&2; }} 2>"$OUT/x.sh"', ER, ()),
                          (f'{{ echo "${FW}"; }} >&23', FW, ()),
                          (f'while false; do\n  echo "${FO}"\n  case "$MODE" in\n    if) : ;;\n  esac\ndone | tee "$OUT/x.sh"', FO, ()),
                          (f'function g {{ echo "${EO}"; }} | tee "$OUT/x"', EO, ()),
                          (f'{{ echo "${FO}"; case "$MODE" in (a) : ;; esac; }} | tee "$OUT/x.sh"', FO, ())):
        kins(line, "K5", f"{x} expanded in code", also)
    # K5: each variable assigned once, whole, in its known form — RD36's filter, none empty, none retired back
    FWL = one(f'{FW}="', "the wording command's assignment")
    UNL, FNL, FOL = one(f"  {UN}=", UN), one(f"  {FN}=", FN), one(f"  {FO}=", FO)
    ERA, WRA = one(f"  {ER}=", ER), one(f"  {rep[evu[1]]}=", rep[evu[1]])
    KDA, OCA = one(f"  {CFG['kb'][0][0]}=", "part 1's dry run"), one(f"  {CFG['o15_clear']}=", "O15's clear")
    ECA, CSA, K2A = one(f"  {CFG['on'][evu[0]]}=", "H0"), one(f"  {off[evu[2]]}=", "U's off"), one(f"  {CFG['kb'][1][1]}=", "part 2")
    for old, new, e, also in (
            (FWL + "\n", FWL + "\n" + f'{FW}+=" --restore"\n', f"{FW} is assigned 2 times", ()),
            (FWL, FWL.replace('fw-wording.sh"', 'fw-wording.sh --restore"'), f"{FW} does not hold its command", ("K5c",)),
            (UNL + "\n", UNL + "\n" + UNL + "\n", f"{UN} is assigned 2 times", ()),
            (FNL + "\n", FNL + "\n" + '  X_OFF_CMD="docker exec -u $DB_OWNER -e DN_DATA_DIR=$PDD_IN $CONTAINER php '
             '$IN_CONTAINER/tools/set_config.php --key followup_enabled --value 0"\n', W5, ()),
            (FOL, FOL.replace("--value 0", "--value 1"), f"{FO} does not hold its command", ()),
            (FNL, FNL.replace(f"--key {qf[1]}", f"--key {qf[0]}"), f"{FN} does not hold its command", ()),
            (ERA, ERA.replace(' DN_VAULT_FILE=\\"\\$d/vault.json\\"', ""), f"{ER} does not hold its command", ()),
            (WRA, WRA.replace("archive $EXPECTED_PLUGIN_COMMIT ", "archive $BASELINE_COMMIT "), f"{rep[evu[1]]} does not hold its command", ()),
            (KDA, KDA.replace(" --dry-run $(LOGW", " $(LOGW"), f"{CFG['kb'][0][0]} does not hold its command", ()),
            (OCA, OCA.replace("--clear 2>&1", "--value 0 2>&1"), f"{CFG['o15_clear']} does not hold its command", ()),
            (ECA, ECA.replace(" " + CUT, ""), "without RD36's filter", ()),
            (CSA, CSA.replace(" " + CUT, "")[:-1] + " " + CUT + '"', "without RD36's filter", ()),
            (K2A, f'  {CFG["kb"][1][1]}=""', f"{CFG['kb'][1][1]} is empty", ()),
            (FNL + "\n", FNL + "\n" + '  K_ON_CMD="docker exec -u $DB_OWNER -e DN_DATA_DIR=$PDD_IN $CONTAINER php $IN_CONTAINER/tools/'
             "set_config.php --key quoted_no_prices_enabled --value 1 2>&1 | sed '/^  AI SETTINGS\\$/,\\$d' "
             '$(LOGW seton-quoted_no_prices_enabled)"\n', "K_ON_CMD, a retired display variable", ("K1",))):
        kweak(old, new, "K5", e, also)
    # K5b (RD24, RD38): names and amounts read off Git, never shown; O15's ids from ctx; K5c (RD39, RVS-15, RD19, RD23)
    a_, b_ = CFG["o15_ids"]
    for line, e in ((f'note "RB109 {CFG["k5b_fee"]}"', "fee product's name"), (f'echo "  {CFG["k5b_plan"]}"', "kit's plan"),
                    (f'note "RB109 {CFG["k5b_comma"]}"', "an amount of the design records"),
                    (f'x={CFG["k5b_plain"]}', "an amount of the design records"),
                    (f'note "RB109 the plans {a_},{b_}"', "O15's ids are in the text"),
                    (f'note "RB109 {b_}, {a_}"', "O15's ids are in the text"),
                    (f'note "RB109 {CFG["ids_bad_text"]}"', "SC-CA1's refused input")):
        kins(line, "K5b", e)
    kweak(RB0, "  # " + CFG["k5b_wh"] + "\n" + RB0, "K5b", "withheld product's name")
    for line, e in (('note "RB109 the restore QD25 decided"', "'QD25' in printed text"),
                    ('echo "  INTERIM SENTENCE AFTER THE ROLLBACK"', "'INTERIM SENTENCE AFTER THE ROLLBACK' in printed text"),
                    ('note "RB109 N-QF13 FIRST"', "'N-QF13 FIRST' in printed text"),
                    ('x="root docs/77 §QF.16"', "'§QF.16' in printed text"),
                    ('note "RB109 cd $REPO && bash scripts/qf-wording-restore.sh"', "'qf-wording-restore' in printed text"),
                    ('note "RB109 after the surcharge and plans"', "'surcharge and plans' in printed text"),
                    ('note "RB109 bash scripts/tax-wording-restore.sh"', "'tax-wording-restore' in printed text")):
        kins(line, "K5c", e)
    for line, e in (("  # QD30's undo\n", "'QD30' anywhere in the text"),
                    ("  # qf-wording-switch-on.sh\n", "'qf-wording-switch-on' anywhere in the text"),
                    ("  # a Surcharge\n", "'surcharge' anywhere in the text")):
        kweak(RB0, line + RB0, "K5c", e)
    # K6: the list probe and the trial on copies (carried); neg093 revived; the new modes (RD5, RD28)
    na = one('  NA_G1="$(qf_php na "$sub/code" "$sub" ', "NA-G1's call")
    g2 = one('  sub="$(qf_copy g2 "$P3B_PIN")" || stop ', "QF-G2's copy")
    NOTES = "    case 'notes':  // notes ROOT DIR — QF-N1, QF-N2, QF-N4, QF-N7 on the copy in DIR (its settings copies beside it)\n"
    NEG092 = ("    case 'neg092': // neg092 ROOT DIR — 092's own negative control on a fourth copy, 5.18.107's\n"
              "        [$root, $dir] = $a;\n"
              "        foreach (['StoreInterface', 'MigrationRunner'] as $l) require_once $root . '/lib/' . $l . '.php';\n"
              "        $p = $rw($dir . '/plugin.sqlite3');\n"
              "        (new MigrationRunner($p, $dir . '/m3', $dir . '/m3.log'))->run();\n"
              "        break;\n\n")
    EXL, FWM = one(f"    case '{ex}':", ex) + "\n", one(f"    case '{fwm}':", fwm) + "\n"
    for old, new, e in (
            (na, na.replace('"$sub/code" "$sub"', '"$sub/code" "$PDD_IN"'), "qf_php na is not given a copy"),
            ("        " + NA_REFUSAL + "\n", "", "first statement does not refuse"),
            ('  o="$(qf_php trial "$sub/code" "$sub" "$MIG109_LAST")"', '  o="$(qf_php trial "$sub/code" "$PDD_IN" "$MIG109_LAST")"',
             "qf_php trial is not given a copy"),
            (g2, g2.replace('sub="$(qf_copy g2 "$P3B_PIN")"', 'sub="$PDD_IN"'), "the copy qf_php trial reads is not qf_copy's"),
            (NOTES, NEG092 + NOTES, "the modes running a MigrationRunner are"),
            (modes["neg093"], "", "the modes running a MigrationRunner are"),
            ('qf_php neg093 "$sub/code" "$sub")"', 'qf_php neg093 "$sub/code" "$PDD_IN")"', "qf_php neg093 is not given a copy"),
            (EXL, EXL + "        (new MigrationRunner($p, $dir . '/x', $dir . '/x.log'))->run();\n", f"mode {ex} runs a MigrationRunner"),
            (FWM, FWM + "        $c = CrmApiClient::fromUcrm($root, []);\n", f"mode {fwm} constructs a CrmApiClient"),
            (modes[wb], modes[wb].replace("$ro(", "$rw(", 1), f"mode {wb} opens a book read-write"),
            (RB0, ins(f'o="$(qf_php rbx "$sub" "${CFG["k6_first"]}")"'), "092's negative control, retired")):
        kweak(old, new, "K6", e)
    # K7 (reviews 2 to 5): the constructs that hide a run, and the one exception held exact (carried)
    for line, e, also in (
            (f'x=QF_TOOL; {LIVE} php "$IN_CONTAINER/${{!x}}" off chase', "an indirect expansion", ()),
            (f"{LIVE} sh -c 'php \"$1\"/tools/sales_f*.php off chase' _ \"$IN_CONTAINER\"", "a glob in a tools/", ()),
            (f'v={FO}; eval "${{!v}}"', "an indirect expansion", ()),
            ("dxo php -r '$c = \"PluginConfig\"; call_user_func([$c, base64_decode(\"c2F2ZU92ZXJyaWRlcw==\")], \"/x\", []);'",
             "call_user_func in code", ()),
            ("dxo php -r '$s = SqliteStore::create(\"/x\"); $f = \"kyc_config.json\"; $s->save($f, []);'",
             "a ->save( whose file name is a variable", ()),
            ('bash "$OUT/x.sh"', "a script run from a variable path", ()),
            ('bash "$REPO/scripts/deploy-hybrid2.sh"', "a script run from a variable path", ()),
            ('bash "$REPO/scripts/deploy-hybrid.sh"2', "a script run from a variable path", ()),
            ('eval "$(cat /dev/null)"', "eval in code", ()), ('if ! command eval "$OUT"; then :; fi', "eval in code", ()),
            ('source "$OUT/x.sh"', "a file sourced in code", ()),
            ('case "$MODE" in *) . "$OUT/x.sh" ;; esac', "a file sourced in code", ()),
            ('bash < "$OUT/x.sh"', "a shell reading a script from a redirection", ()),
            ('cat "$OUT/x.sh" | bash', "a shell reading a pipe", ()),
            (f'T=x.php; {LIVE} php "$IN_CONTAINER/tools/$T" off chase', "held in a variable", ()),
            (f'{LIVE} php -f /x/tools/x.php', "php -f in code", ()),
            ("dxo php -r '$m = \"writeKycFile\"; KycService::$m(\"/x\", []);'", "a writer named as a string", ()),
            ("printf -v X '%s' x", "printf -v in code", ()),
            (f'exec 9>&1 >"$OUT/x.sh"; echo "${FO}"; exec >&9 9>&-', "exec redirecting the script's output", ()),
            ('docker exec -i "$CONTAINER" sh <<\'EOS\'\n//usr/bin/env php /x/tools/set_config.php --key followup_enabled --value 0\nEOS',
             "a shell reading a script from a redirection", ("K5",)),
            ('bash <<\'EOS\'\n. "$OUT/x.sh"\nEOS', "a shell reading a script from a redirection", ()),
            ('"source" "$OUT/x.sh"', "eval, source or . run as a command", ()),
            ('if . "$OUT/x.sh"; then :; fi', "eval, source or . run as a command", ()),
            ('command . "$OUT/x.sh"', "eval, source or . run as a command", ()),
            ('e\\val "$OUT"', "eval, source or . run as a command", ()),
            (f"{LIVE} sh -c '. \"$1\"' _ \"$OUT/x.sh\"", "inside a shell's command string", ()),
            ('bash -s < "$OUT/x.sh"', "a shell reading a script from a redirection", ()),
            ('bash <<<"$(cat "$OUT/x.sh")"', "a shell reading a script from a redirection", ()),
            ('cat "$OUT/x.sh" | /bin/sh', "a shell reading a pipe", ()),
            ('cat "$OUT/x.sh" | docker exec -i "$CONTAINER" sh', "a shell reading a pipe", ()),
            ('docker exec -i "$CONTAINER" sh -s -- "$IN_CONTAINER" <<\'PHP\'\n//usr/bin/env php "$1/tools/set_config.php" --key '
             'followup_enabled --value 0\nPHP', "a shell reading a script from a redirection", ("K5",)),
            ('sh -s "$IN_CONTAINER" < "$OUT/x.sh"', "a shell reading a script from a redirection", ()),
            ('bash <(cat "$OUT/x.sh")', "a shell reading a script from a redirection", ()),
            ('dxo sh -ec \'. "$1"\' _ "$OUT/x.sh"', "inside a shell's command string", ()),
            ("bash -c -- '. ./s.sh'", "inside a shell's command string", ()),
            ('$\'source\' "$OUT/x.sh"', "eval, source or . run as a command", ()),
            ("$'\\x2e' \"$OUT/x.sh\"", "eval, source or . run as a command", ()),
            ('2>/dev/null . "$OUT/x.sh"', "eval, source or . run as a command", ()),
            ('time -p . "$OUT/x.sh"', "eval, source or . run as a command", ()),
            (f'command exec >"$OUT/x.sh"; echo "${FO}"; command exec >/dev/tty', "exec redirecting the script's output", ())):
        kins(line, "K7", e, also)

    # the controls that must pass: shapes a derivation may need, each once refused by an earlier checker (carried); and
    # one per rule or reason 5.18.109 adds
    for line, what in ((f'say_q() {{ echo "  ${FO}" >&2; }}', "a function printing to standard error"),
                       (f'say_q() {{ echo "  ${FO}" 2>"$OUT/e"; }}', "a function sending its errors to a file"),
                       (f'if ( true ) then echo "  ${FO}" 2>"$OUT/e"; fi', "an if whose condition is a subshell"),
                       (f'{{ echo "${FO}"; }} >&2', "a group printed to standard error"),
                       ('printf "%s" "$x" | grep -c sh', "a pipe into grep looking for the word sh"),
                       ('printf "%s" "$x" | sed "s/-/ dash /g"', "a pipe into sed whose text holds the word dash"),
                       ('grep -c bash < "$OUT/f"', "a grep for the word bash reading a file"),
                       ('printf x | docker exec -i "$CONTAINER" sh -c \'cat > "$1"\' _ f', "a pipe into a container's sh -c 'cat'"),
                       ('exec 3>&1', "exec keeping a copy of standard output"), ('exec 3>&-', "exec closing a descriptor"),
                       ('FIND_ARGS=(. -type f -name "*.php")', "an array beginning with ."),
                       ('ROLES=(source target)', "an array holding source"), ('command -v source >/dev/null', "command -v source"),
                       ('X="$(case "$MODE" in (a) echo 1 ;; esac)"', "a ( case pattern inside a command substitution"),
                       ('case "$MODE" in a|b) sh -c \'true\' ;; esac', "a case pattern's alternatives before sh -c"),
                       ('n=$((${#x}+1)); m=$(( x > 0 ? 1 : 0 ))', "arithmetic with a length and a ternary"),
                       (f'note "RB109 off {qf[0]} first, then set {qf[1]} 0 — words, never run"', "switch writes in words"),
                       (f'echo "      --key {qf[1]} --value 0" >&2', "a printed --key, to standard error"),
                       (f"printf '\\n      %s' \"${CR}\"", "a display variable printed by printf, as pb_para prints"),
                       (f'note "RB109 set {e4[0]} sales, then --key {O15_KEY} — words, never run"',
                        "Part E's and O15's settings written in words (RD29)"),
                       (f'echo "      ${CFG["kb"][0][0]}" >&2', "a display variable printed to standard error"),
                       (f'note "RB109 $(rb_var {qf[1]} off)"', "rb_var's print inside a note"),
                       ('note "RB109 tools/set_config.php prints every setting after it saves — words"', "set_config in words"),
                       ('X=""', "an empty variable that is no display variable"),
                       ('note "RB109 scripts/fw-wording.sh and tools/seed_knowledge.php: the owner\'s own, printed alone"',
                        "the wording script and the seed tool named in words"),
                       (f'note "RB109 a fictitious 23,456 for plan {a_}"', "a fictitious amount, one of O15's ids alone"),
                       ('note "RB109 no wording restore is printed (RD19, RD39)"', "the restore's absence in words")):
        kpass(RB0, ins(line), what)
    kpass(SCA, SCA + f'  w="$(sc_no "$inst" {e4[0]} x "y")"\n', "one more refusal in sc_after, its key of the closed set")
    kpass(V1E, V1E.replace("; if do_rollback", '; echo "  (no QF-RB1 here)"; if do_rollback'), "an echo in V1 before do_rollback")
    kpass("  local scb sca scx\n", "  # MG-G1's reading of 093 decides whether one more row is accepted below\n  local scb sca scx\n",
          "a comment in lk_rows_judge")
    kpass(EXL, EXL + "        $sx = MigrationRunner::splitStatements('');\n", f"mode {ex} splitting statements, running none")
    kpass(RB0, "  # 5.18.108's QD25 restore, retired (RD39)\n" + RB0, "QD25 named in a comment, as a record")

    # the run's folder (DS3-fix1, carried): made in the main shell before any subshell reads it — weakened copies
    fsum, n_fold = folder_check(t), [0]

    def fweak(old, new, tag, name):
        if t.count(old) != 1:
            fails.append(f"FOLDER CHECK CONTROL: its anchor is found {t.count(old)} times: {old[:100]!r}")
            return
        try:
            folder_check(t.replace(old, new))
        except SystemExit as e:
            if tag in str(e) and name in str(e):
                n_fold[0] += 1
            else:
                fails.append(f"FOLDER CHECK CONTROL: the weakened copy ({name}) was refused for another reason: {str(e)[:300]}")
            return
        fails.append(f"FOLDER CHECK CONTROL: a weakened copy passed ({tag}, {name})")

    fweak(RB0, "", "(B)", "rb_pre109")
    fweak('  [ -n "$CIH_BASE" ] || return 1   # never cih_init here: vn_book_copy runs in $( … ) (cih_main)\n',
          "  cih_init || return 1\n", "(A)", "vn_book_copy")
    qa = 'qf_after() {\n  local inst="$1" sub o n v bad j\n'
    fweak(qa + "  cih_main || true   # the run's folder, made in this shell before the readings on copies below, which run in "
          "$( … ) (DS3-fix1)\n", qa, "(B)", "qf_after")

    if fails:
        raise SystemExit(_hide(f"KEEP CHECK CONTROL: {len(fails)} failure(s): " + " | ".join(fails)))
    missing = sorted(set(RULES) - proved) + [x for x in NEED if not any(x in s for s in said)]
    missing += [k for k in CFG["keys"] if not any(s.startswith(f"the key {k} ") for s in said)]
    if missing:
        raise SystemExit(f"KEEP CHECK CONTROL: no weakened copy of its own proves {missing}")
    print(f"  keep check: the act clauses meet {len(acts)} key write(s) in the result, each display text — owner_cmds' "
          f"{len(oc_named)} lines naming a key after --key among them (RD29) — accepted")
    print(f"  keep check: K1–K7 with K4b, K5b and K5c ({len(DISPLAY_VARS)} named display variables, {len(CFG['keys'])} keys "
          f"never written); {n_ctl[0]} weakened copies, each refused by exactly the checks named for it and by the rule it "
          f"is for — every rule proved by one, every reason 5.18.109 adds by its own; {len(multi)} of them refused by a "
          "second rule too, named beside it:")
    for what, want in multi:
        print(f"    {'+'.join(want)}: {_hide(what)}")
    print(f"  keep check pass controls: {n_pass[0]} legitimate shapes, none refused")
    print("  folder check: " + fsum)
    print(f"  folder check control: {n_fold[0]} weakened copies, each refused for its own reason")
    ctx["kc109"] = {"rules": len(RULES), "copies": n_ctl[0], "multi": [_hide(w) for w, _ in multi], "pass": n_pass[0],
                    "folder": n_fold[0]}
