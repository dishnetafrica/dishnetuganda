# keepcheck108.py — the whole-text checks of the 5.18.108 derivation (root docs/77 §QF.15.3; root docs/76 §T.8's rule,
# carried): K1–K7 with K4b and K5b over the result, each with weakened copies refused for their own reason alone, then
# folder_check and its weakened copies. derive108.py calls run(doc, ctx) after the last part; nothing here edits the
# result — a weakened copy is a string, judged and dropped. Carried from wip/derive-5.18.107/keepcheck107.py, whose
# subjects moved: the tokenizer and the display text below, K2, K4 and K7 unchanged; K3, K6 and the folder check
# re-pointed. 5.18.108's own (wip/derive-5.18.108/MAP.md, "keepcheck107.py" and "critic:keepcheck"; root docs/77
# §QF.15.3 where they differ):
#   K1   the act clause covers the five switches neither the deploy nor its rollback ever writes (QD28): Part QF's two and
#        K's, Q's and W.1's; the drain retired (QD15), so burst-drain is in no code, live or on a copy
#   K4b  the _schema_checks rows judged by exact equality alone, and R7 and RB judging the ledger the same (QD5): 5.18.107's
#        one-row acceptance for 092's first apply, lk_mg_g1 and the "either" rule across a rollback retired
#   K5   partDV's seven display variables, each in one of its two known forms — a literal right-hand side (QD25's restore,
#        QD14's two repairs) or the set_config owner form (QD14's off pair, QD24's on pair); 5.18.107's seven retired
#   K5b  no product name, plan name or amount of root docs/77 §QF.16's anywhere in the text (QD24; the header's log rule)
#   K6   the modes running a MigrationRunner are trial and neg (neg092 retired, QD5)
#
# Display text (root docs/76 §T.8, root docs/75 §L.1), defined once for K1 and K5 by a shell tokenizer, per command
# rather than per line:
#   - the arguments of echo, ok, bad, note, stop and hdr;
#   - a printf's arguments, unless it is printf -v, piped into a command other than tee, or writing into >( … );
#   - the right-hand side of each named display variable (DISPLAY_VARS, the same list as partDV's) when its assignment is
#     the whole command.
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

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from d108lib import folder_check, git
import partDV

DISPLAY_VARS = ["QF_RESTORE_CMD", "QF_FULL_OFF_CMD", "QF_FEES_OFF_CMD", "QF_FEES_ON_CMD", "QF_FULL_ON_CMD",
                "QF_FULL_REPAIR_CMD", "QF_FEES_REPAIR_CMD"]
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
    # redir_out: standard output to a file; err_file: standard error to a file (not /dev/null, not &N); to_err: >&2 (review 4)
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
DOCKER_ARG_OPTS = {"-u", "-e", "-w", "--user", "--env", "--workdir", "--env-file"}   # docker exec options taking a value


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
        # grp: len(spans) at each open group (review 3); closed: the group whose closer this command follows; pat: a case
        # pattern is being read, where keywords are words (review 4); pin: this command reads the last one's pipe (review 5)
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
            # (review 4) a group's output is decided at the end of the command after its closer: a pipe, or a redirection
            # there of standard output or standard error to a file, makes the display text inside it code; >&2 alone
            # leaves it on the terminal (review 5)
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
        # (review 2) output that goes anywhere but the terminal is code: any pipe (tee included: it can feed a shell), a
        # process substitution, or standard output redirected to a file; a redirection of standard error (2>…, >&2) is not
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
                if delim == "PHP" and quoted and owner == "cat":   # (review 5) quoted, so nothing in it expands; read by cat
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
                fd_in = not (pre.isdigit() and pre != "0")   # (review 5) standard input, unless another descriptor is named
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
                    if t.startswith("&", i + k):   # a duplication or a close: >&2 is standard error; 3>&1, 2>&1 move nothing out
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


# ── K1 — no clear, no by-hand put-back; the switch tool only shown or checked, on copies; the wrapper only in display
#    text; no switch ever written by the deploy or its rollback (root docs/77 §QF.15.3 QD28, §QF.15.4); the drain gone
#    (QD15) ──
# QD28: Part QF's two switches (off at the deploy; the owner turns them on after it, §QF.16 step 5) and K's, Q's and W.1's
# (on since 30 Nov–1 Dec) are all the owner's. The act, not the word (root docs/76 §T.8): a switch set by a tool's verb,
# given to set_config's --key or named in a settings write, in code — display text names them freely (the printed
# commands, NS-G1's stop, the summary's remedy). The drain: 5.18.107 accepted one form, qf_tool "$X" --check burst-drain
# on a copy; 5.18.108 runs no drain (rb_drain and sa_bd retired, QD15), so burst-drain in code is refused in every form, a
# copy's included — a negative guard alone, its controls kept and one added (critic:keepcheck).
SWITCHES = ("quote_fees_enabled", "connection_quote_full_enabled", "quoted_no_prices_enabled", "connection_quote_enabled",
            "ai_burst_merge_enabled")
_SW = "(" + "|".join(SWITCHES) + r")\b"
ACT_SET = re.compile(r"\b(?:set|on|off|skip|erase)\s+[\"']?" + _SW)
ACT_KEY = re.compile(r"--key(?:\s+|=)[\"']?" + _SW)
ACT_SAVE = re.compile(r"(?:saveOverrides|writeKycFile)\s*\([^;]*?" + _SW)


def _func_lines(v, name):
    """the line numbers of a top-level function's body: from its 'name() {' line to the next line that is '}'"""
    start = [n for n, raw, _ in v.lines if raw.startswith(f"{name}() {{")]
    if len(start) != 1:
        return set()
    end = next((n for n, raw, _ in v.lines if n > start[0] and raw == "}"), None)
    return set(range(start[0], (end or start[0]) + 1))


SHA_LINE = re.compile(r"^[0-9a-f]{64}  tools/(?:sales_followup|set_config)\.php$")
EXPECTED_LINE = re.compile(r'^EXPECTED_CHANGED="[^"$`;&|]*"$')   # the whole line one plain assignment, nothing expanded or run
GREP_ARG = re.compile(r"""\bgrep -[A-Za-z]+ (?:'[^']*'|"(?:[^"\\]|\\.)*") "\$DEST/tools/$""")   # the grep's own file argument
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
    # the switch tool is reached only through qf_tool: $QF_TOOL in code once, in qf_tool's body; its names in code only in
    # the sha256 lists, EXPECTED_CHANGED, their own definition and the put-back's tools reading (§T.14: closed, not shaped)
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
        for rx, what in ((ACT_SET, "set by a tool's verb"), (ACT_KEY, "given to set_config's --key"),
                         (ACT_SAVE, "named in a settings write")):
            for m in rx.finditer(code):
                bad.append(("K1", f"line {n}: the switch {m.group(1)} {what} outside display text — the deploy and its "
                                  f"rollback write no switch (QD28) ({raw.strip()[:90]})"))
        if "burst-drain" in code:
            bad.append(("K1", f"line {n}: burst-drain in code — the drain reading retired with the drain (QD15), live and "
                              f"on a copy alike ({raw.strip()[:90]})"))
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


# ── K3 — 5.18.108's V1 runs no QF-RB1 and no switch-tool verb before do_rollback; qf_rb1 is in no code (carried) ──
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


# ── K4b — 5.18.108 (root docs/77 §QF.15.3 QD5): lk_rows_judge accepts the _schema_checks rows by exact equality alone, and
#    R7 and RB judge the migration ledger the same in every mode. 5.18.108's first boot applies no migration, and neither
#    does a rollback to 5.18.107, so 5.18.107's one-row acceptance for 092's first apply (scx, its elif, lk_mg_g1) and
#    R7's "either" rule across a rollback retired: kept, they would only widen what is accepted ──
K4B_LOCAL = "local scb sca"
K4B_READ = 'scb="$(qf_kv "$b0" sc)"; sca="$(qf_kv "$a0" sc)"'
K4B_EQ = 'if [ "$sca" = "$scb" ]; then ok "$c every _schema_checks row unchanged $w'
K4B_ELSE = 'else bad "$c a _schema_checks row changed $w ('
DBJ_SAME = 'local mg="same"; [ "$bl" = "$nl" ] || mg="other"'
DBJ_CALL = re.compile(r'\bdb_judge (R7|RB) "[^"]*" "[^"]*" "[^"]*" (strict|loose)\s*$')
DBJ_CALLS = [("R7", "loose"), ("R7", "strict"), ("RB", "strict")]


def k4b(v):
    bad, t = [], v.t
    body = _func(t, "lk_rows_judge")
    if body is None:
        return [("K4b", "lk_rows_judge is not defined")]
    lines = [l.strip() for l in body.split("\n") if l.strip() and not l.lstrip().startswith("#")]
    rd = [k for k, l in enumerate(lines) if l == K4B_READ]
    eq = [k for k, l in enumerate(lines) if l.startswith(K4B_EQ)]
    if len(rd) != 1 or len(eq) != 1:
        bad.append(("K4b", f"lk_rows_judge's exact equality of the _schema_checks rows found {len(eq)} times and their "
                           f"reading {len(rd)} times, not once each (QD5)"))
    elif not (eq[0] == rd[0] + 1 and eq[0] + 1 < len(lines) and lines[eq[0] + 1].startswith(K4B_ELSE)
              and lines[eq[0] + 1].endswith("; fi")):
        bad.append(("K4b", "lk_rows_judge accepts the _schema_checks rows other than by exact equality: their reading, the "
                           "exact equality and its FAIL are not three lines in a row (QD5: the one-row acceptance retired)"))
    sc = [l for l in lines if re.search(r"\bsc[abx]\b|_schema_checks|MIG107_SC|\blk_mg_g1\b", l)]
    if len(sc) != 4 or sc[0] != K4B_LOCAL:
        bad.append(("K4b", f"lk_rows_judge names the _schema_checks rows in {len(sc)} lines, not in their locals, their "
                           "reading, the exact equality and its FAIL alone (QD5)"))
    if len([l for l in body.split("\n") if "_schema_checks" in l and re.search(r"\b(?:ok|note)\b", l)]) != 1:
        bad.append(("K4b", "lk_rows_judge has an acceptance of the _schema_checks rows other than the exact equality (QD5)"))
    for n, raw, code in v.code_lines():
        if re.search(r"\blk_mg_g1\b|\bdb_mig107\b", code):
            bad.append(("K4b", f"line {n}: lk_mg_g1 or db_mig107 in the code — retired with 092's first apply (QD5)"))
    # R7 and RB: db_judge reads the ledger the same in every mode, called with its five words alone
    dl = _func_lines(v, "db_judge")
    dbody = [v.lines[n - 1][2] for n in sorted(dl)]
    if not dl or sum(c.count(DBJ_SAME) for c in dbody) != 1 or any(re.search(r"\$\{?[6-9@*]", c) for c in dbody):
        bad.append(("K4b", "db_judge does not judge the migration ledger the same in every mode, by its five words alone "
                           "(QD5: R7 and RB judge \"same\" again)"))
    calls, other = [], []
    for n, raw, code in v.code_lines():
        if n in dl:
            continue
        for m in re.finditer(r"\bdb_judge\b", code):
            c = DBJ_CALL.match(code, m.start())
            if c:
                calls.append((c.group(1), c.group(2)))
            else:
                other.append(n)
    if sorted(calls) != DBJ_CALLS or other:
        bad.append(("K4b", f"db_judge is called {sorted(calls)}, and other than with its five words on lines {other[:3]} — "
                           "R7 strict and loose, RB strict, no sixth word (QD5: 5.18.107's either rule retired)"))
    return bad


# ── K5 — no writer of a key in the code; two known exceptions; the named display variables assigned once, each in one of
#    its two known forms, printed, never run; 5.18.107's seven retired (root docs/77 §QF.15.3 QD14, QD15, QD24, QD25) ──
WRITER = re.compile(r"saveOverrides\s*\(|writeKycFile\s*\(|->save\(\s*[\"']kyc_config\.json[\"']"
                    r"|(?<![\w./-])php\s+[\"']?[^\s\"']*tools/set_config\.php"
                    r"|(?:qf_tool\s+\"\$[A-Za-z0-9_]+(?:/ss)?\"|sales-followup\.sh[\"']?|sales_followup\.php[\"']?)\s+(?:on|off|skip|set|erase)\b")
SET_CONFIG = "docker exec -u $DB_OWNER -e DN_DATA_DIR=$PDD_IN $CONTAINER php $IN_CONTAINER/tools/set_config.php"
CUT = "2>&1 | sed '/^  AI SETTINGS\\$/,\\$d'"


def _repair(key):
    """QD14's repair for KEY, one literal right-hand side: the release commit's lib/, profiles/ and tools/ from Git into a
    folder of the book's owner's own in the container's /tmp, its set_config run there on the live data folder with a
    vault of its own in that folder, the folder removed after, its exit status kept, its output cut, its own log"""
    return (r"""git -C $REPO archive $EXPECTED_PLUGIN_COMMIT $PLUGIN/lib $PLUGIN/profiles $PLUGIN/tools | docker exec -i -u $DB_OWNER $CONTAINER sh -c 'd=\$(mktemp -d) && tar -xf - -C \"\$d\" && DN_DATA_DIR=\"\$1\" DN_VAULT_FILE=\"\$d/vault.json\" php \"\$d/\$2/tools/set_config.php\" --key \"\$3\" --value 0; r=\$?; [ -z \"\$d\" ] || rm -rf -- \"\$d\"; exit \$r' _ $PDD_IN $PLUGIN """
            + f"{key} {CUT} $(LOGW repair-{key})")


# the literal form, each variable's whole right-hand side: QD25's restore and QD14's two repairs
DV_RHS = {
    "QF_RESTORE_CMD": "cd $REPO && bash scripts/qf-wording-restore.sh $(LOGW qf-wording-restore)",
    "QF_FULL_REPAIR_CMD": _repair("connection_quote_full_enabled"),
    "QF_FEES_REPAIR_CMD": _repair("quote_fees_enabled"),
}
# the set_config owner form (5.18.107's K and Q form, re-keyed): QD14's off pair, connection_quote_full_enabled first (its
# first alone is QD32's remedy), and QD24's on pair, quote_fees_enabled first (§QF.16 step 5)
DV_OWNER = {"QF_FULL_OFF_CMD": ("connection_quote_full_enabled", "0", "setoff"),
            "QF_FEES_OFF_CMD": ("quote_fees_enabled", "0", "setoff"),
            "QF_FEES_ON_CMD": ("quote_fees_enabled", "1", "seton"),
            "QF_FULL_ON_CMD": ("connection_quote_full_enabled", "1", "seton")}
# 5.18.107's seven: the drain's three wrapper commands (QD15) and K's and Q's set_config commands (QD24)
RETIRED_DV = ("BD_OFF_CMD", "BD_DRAIN_CMD", "W1_ON_CMD", "K_OFF_CMD", "Q_OFF_CMD", "K_ON_CMD", "Q_ON_CMD")
if set(DV_RHS) & set(DV_OWNER) or sorted(set(DV_RHS) | set(DV_OWNER)) != sorted(DISPLAY_VARS):
    raise SystemExit("KEEP CHECK: each display variable has exactly one known form (QD24), and only those have one")


def k5(v):
    bad, t = [], v.t
    if DISPLAY_VARS != partDV.DISPLAY_VARS or sorted(RETIRED_DV) != sorted(partDV.RETIRED_VARS):
        bad.append(("K5", "keepcheck108's display variables, or the retired ones, are not partDV's lists"))
    hits = []
    for n, raw, code in v.code_lines():
        for m in WRITER.finditer(code):
            hits.append((n, raw, m.group(0)))
    slr = [h for h in hits if '->save("kyc_config.json", ["tenant_profile" => $profile])' in h[1]
           and "SqliteStore::create($__live)" in h[1]]
    qca6 = [h for h in hits if "tools/set_config.php" in h[2] and "ucrm_quote_organization_id" in h[1]
            and "--value disabled" in h[1] and 'DN_DATA_DIR="$d"' in h[1] and 'DN_VAULT_FILE="$d/vault.json"' in h[1]]
    rest = [h for h in hits if h not in slr and h not in qca6]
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
    if rest:
        bad.append(("K5", f"{len(rest)} writer(s) in the code besides the two exceptions — 5.18.108 writes no key (root "
                          "docs/77 §QF.15.4): " + "; ".join(f"line {n}: {w}" for n, _, w in rest[:4])))
    # set_config.php named in code only where it is read, never where it could be run (§T.14: closed, not shaped): the
    # sha256 lists, EXPECTED_CHANGED, a grep of the installed file, the put-back's tools reading, and Q-CA6's one run
    q6n = {qca6[0][0]} if len(qca6) == 1 else set()
    for n, raw, code in v.code_lines():
        # RB's failure labels, printed later: a word list with no command in it (review 2: never a "php" or a "docker")
        labels = [x.span() for x in re.finditer(r'\bRB_[A-Z]+="\$RB_[A-Z]+ [^"$`;&|]*"', code)
                  if not re.search(r"(?<![\w./:-])(?:php|docker|sh|bash)\b", x.group(0))]
        for m in re.finditer(r"set_config\.php", code):
            if any(a < m.start() < b for a, b in labels):
                continue
            if _reader(n, raw, code, m.start(), extra=(
                    lambda n, raw, code, pos: bool(GREP_ARG.search(code[:pos])),
                    lambda n, raw, code, pos: n in q6n and code.count("set_config.php") == 1 and code[max(0, pos - len(Q6_RUN)):pos] == Q6_RUN)):
                continue
            bad.append(("K5", f"line {n}: set_config.php named in code outside its readers and Q-CA6's run ({raw.strip()[:90]})"))
    # the named display variables
    for var in DISPLAY_VARS:
        # every form that sets it (review 2): NAME=, NAME+=, printf -v NAME, read/declare/local/export … NAME
        asg = [(n, raw) for n, raw, code in v.code_lines()
               for _ in re.finditer(rf"(?<![\w$]){var}\+?=|\bprintf\s+-v\s*{var}\b|\b(?:read|declare|typeset|local|export|readonly)\b[^;&|\n]*\b{var}\b", code)]
        if len(asg) != 1:
            bad.append(("K5", f"{var} is assigned {len(asg)} times, not once"))
        else:
            n, raw = asg[0]
            m = re.match(rf'^\s*{var}="(.*)"$', raw)
            if not m:
                bad.append(("K5", f"line {n}: {var}'s assignment is not the whole command"))
            elif var in DV_RHS:
                if m.group(1) != DV_RHS[var]:
                    bad.append(("K5", f"line {n}: {var} does not hold its command"))
            elif var in DV_OWNER:
                key, val, lab = DV_OWNER[var]
                if m.group(1) != f"{SET_CONFIG} --key {key} --value {val} {CUT} $(LOGW {lab}-{key})":
                    bad.append(("K5", f"line {n}: {var} does not hold its command"))
            else:
                bad.append(("K5", f"line {n}: {var} has no known form (QD24)"))
            off = sum(len(r) + 1 for _, r, _ in v.lines[:n - 1]) + raw.index(f"{var}=") + len(var) + 2
            if v.cls_at(off) != "D":
                bad.append(("K5", f"line {n}: {var}'s right-hand side is not display text"))
        shown = 0
        for m in re.finditer(rf"\$\{{?{var}\b", t):
            c = v.cls_at(m.start())
            n = t.count("\n", 0, m.start()) + 1
            raw = v.lines[n - 1][1]
            if n in v.skipped or c == "X":
                continue
            if c == "D":
                shown += 1
                continue
            line_code = v.lines[n - 1][2]
            col = m.start() - (t.rfind("\n", 0, m.start()) + 1)
            pre = line_code[:col]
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
    # 5.18.107's seven (QD15, QD24): named nowhere but in a comment — never assigned, expanded or printed again
    for var in RETIRED_DV:
        at = [m.start() for m in re.finditer(rf"\b{var}\b", t)
              if v.cls_at(m.start()) != "X" and (t.count("\n", 0, m.start()) + 1) not in v.skipped]
        if at:
            bad.append(("K5", f"line {t.count(chr(10), 0, at[0]) + 1}: {var}, a retired display variable, named outside a "
                              f"comment {len(at)} time(s) (QD15, QD24)"))
    return bad


# ── K5b — no product name, plan name or amount of root docs/77 §QF.16's anywhere in the text: never printed, never in a
#    command, never in a comment (QD24; the header's rule, never a product's name or a price in the log). The names are
#    §QF.16's, typed as the design gives them, and the pin's fee products, read off Git in run() as partT reads them; an
#    amount is matched whole, never inside a longer number ──
QF16_NAMES = ("Support Charges", "Residential (up to 350 Mbps)", "Starlink Residential Lite ( up to 100 Mbps)",
              "existing customers", "285,185", "285185", "203,704", "203704", "50,000")


def k5b(v, names):
    bad, t = [], v.t
    for s in sorted(set(QF16_NAMES) | set(names)):
        rx = (r"(?<![0-9,.])" + re.escape(s) + r"(?![0-9])") if re.fullmatch(r"[0-9,]+", s) else re.escape(s)
        at = [m.start() for m in re.finditer(rx, t, re.I)]
        if at:
            bad.append(("K5b", f"line {t.count(chr(10), 0, at[0]) + 1}: {s!r} in the text {len(at)} time(s) — no product "
                               "name, plan name or amount of root docs/77 §QF.16's is written into the script (QD24)"))
    return bad


# ── K6 — the trial and the list probes touch copies only; the modes running a MigrationRunner are trial and neg (5.18.108:
#    neg092 retired with 092's first apply, root docs/77 §QF.15.3 QD5; mg reads 092 through MigrationRunner::splitStatements
#    on :memory: and runs no runner) ──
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
    if mr_modes != ["neg", "trial"]:
        bad.append(("K6", f"the modes running a MigrationRunner are {mr_modes}, not trial and neg (neg092 retired, QD5)"))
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
    # the shell side: each mode above, and na, called only with a copy made by qf_copy; QF_PHP run only by qf_php
    if len([1 for _, _, code in v.code_lines() if re.search(r"\$\{?QF_PHP\b", code)]) != 1 or \
            not re.search(r'(?m)^qf_php\(\) \{ dxo php [^\n]*-r "\$QF_PHP" "\$@"; \}', t):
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


# ── K7 — no construct that can hide a run (§T.14, review 2 of the derived script). K1's and K5's readers recognise a tool
#    by its name; a name built by a glob, a variable, an indirect expansion, a string handed to a shell or an eval would pass
#    them. None of these constructs is in the script, so each is refused outright, with one named exception: the documented
#    put-back, bash "$REPO/scripts/deploy-hybrid.sh". A name assembled by concatenation stays beyond any text check; the
#    rehearsal runs the script (§T.11) ──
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
        for what in found:   # the line is counted only for a finding: 10,000 commands, each a scan of the text, cost seconds
            n = v.t.count("\n", 0, at) + 1
            bad.append(("K7", f"line {n}: {what} in code ({v.lines[n - 1][1].strip()[:80]})"))
    return bad


def keep_check(t, names=()):
    try:
        v = View(t)
    except ParseError as e:
        return [("PARSE", str(e))]
    return k1(v) + k2(v) + k3(v) + k4(v) + k4b(v) + k5(v) + k5b(v, names) + k6(v) + k7(v)


def _catalogue_names(ctx):
    """K5b's names read off Git: the pin's fee products, by name and match (assets/shop/catalogue.json, kind fee), as partT
    reads them; at least one of them is a name root docs/77 §QF.16 gives too (the control that the two lists agree)"""
    raw = git(ctx["repo"], "show", f"{ctx['pin_full']}:{ctx['plugin']}/assets/shop/catalogue.json").decode()
    fees = [it for it in json.loads(raw).get("items", []) if isinstance(it, dict) and it.get("kind") == "fee"]
    names = sorted({str(s).strip() for it in fees for s in [it.get("name", "")] + list(it.get("match") or []) if str(s).strip()})
    if not names or not set(names) & set(QF16_NAMES):
        raise SystemExit(f"KEEP CHECK CONTROL (K5b): the pin's catalogue names no fee product root docs/77 §QF.16 names too "
                         f"({names}) — K5b's two lists do not agree")
    return names


NSG1_WORDS = "connection_quote_full_enabled off first, then quote_fees_enabled"   # NS-G1's stop: the off order, in words
RULES = ("K1", "K2", "K3", "K4", "K4b", "K5", "K5b", "K6", "K7")


def run(doc, ctx):
    names = _catalogue_names(ctx)
    kb = keep_check(doc.t, names)
    if kb:
        raise SystemExit("KEEP CHECK: " + "; ".join(f"{a}: {b}" for a, b in kb[:12]))
    t = doc.t
    v0 = View(t)
    n_ctl, proved = [0], set()

    def kweak(old, new, tag, what, expect):
        """a weakened copy: refused by exactly the checks named in tag (one, or a tuple), and among the messages the one its
        rule gives (expect), so a copy that two rules refuse still proves the rule it is there for (review 2)"""
        if doc.t.count(old) != 1:
            raise SystemExit(f"KEEP CHECK CONTROL ({what}): its anchor is found {doc.t.count(old)} times: {old[:100]!r}")
        got = keep_check(doc.t.replace(old, new), names)
        tags = sorted({a for a, _ in got})
        want = sorted(tag) if isinstance(tag, tuple) else [tag]
        if tags != want:
            raise SystemExit(f"KEEP CHECK CONTROL ({what}): refused for {tags or 'nothing'}, not for exactly {want}: {got[:3]}")
        if not any(expect in m for _, m in got):
            raise SystemExit(f"KEEP CHECK CONTROL ({what}): refused, but not by the rule it is for ({expect!r}): {got[:3]}")
        proved.update(a for a, m in got if expect in m)
        n_ctl[0] += 1

    def one(prefix, what):
        """the one line of the result that starts with prefix"""
        ls = [l for l in t.split("\n") if l.startswith(prefix)]
        if len(ls) != 1:
            raise SystemExit(f"KEEP CHECK CONTROL ({what}): {len(ls)} line(s) start {prefix[:60]!r}, not one")
        return ls[0]

    # (QD28) the act clauses meet switch writes in the result's display text — the printed off and on commands, the
    # summary's remedy — and the tokenizer accepts each; NS-G1's stop names the off order in words, once, as display text
    acts = [(m.start(), m.end()) for rx in (ACT_SET, ACT_KEY, ACT_SAVE) for m in rx.finditer(t)]
    if not acts or any(set(v0.mask[a:b]) != {ord("D")} for a, b in acts):
        raise SystemExit(f"KEEP CHECK CONTROL (K1): the act clauses meet {len(acts)} switch write(s) in the result's text, not "
                         "each one display text (QD28)")
    ns = [m.start() for m in re.finditer(re.escape(NSG1_WORDS), t)]
    if len(ns) != 1 or set(v0.mask[ns[0]:ns[0] + len(NSG1_WORDS)]) != {ord("D")}:
        raise SystemExit(f"KEEP CHECK CONTROL (K1): NS-G1's stop naming the off order in words is found {len(ns)} time(s), not "
                         "once as display text (QD28)")
    print(f"  keep check: the act clauses meet {len(acts)} switch write(s) in the result, each in display text, and NS-G1's stop "
          "names the off order in words as display text — accepted (QD28)")
    RB0 = one("  cih_main || note \"LK-RB0 the run's folder", "rb_pre108's cih_main line") + "\n"
    if ctx["src_text"].count(RB0) != 1 or t[:t.index(RB0)].count("\n") + 1 not in _func_lines(v0, "rb_pre108"):
        raise SystemExit("KEEP CHECK CONTROL: rb_pre108's cih_main line is not 5.18.107's byte for byte, or not in rb_pre108's "
                         "body — the weakened copies inserted after it would test another place")

    def ins(line):   # a line inserted in code, after rb_pre108's cih_main line
        return RB0 + "  " + line + "\n"

    LIVE = 'docker exec -u "$DB_OWNER" -e DN_DATA_DIR="$PDD_IN" "$CONTAINER"'
    W5 = "writer(s) in the code besides the two exceptions"
    N5 = "set_config.php named in code outside its readers"
    # K1
    kweak("  qf_keep_and_baseline\n", "  qf_clear_and_baseline\n  qf_keep_and_baseline\n", "K1", "the clear call re-inserted", "a clear call")
    kweak(RB0, ins('sub="$(qf_copy rbx "$P3B_PIN")" && qf_tool "$sub" status'), "K1", "the switch tool run with another verb",
          "the switch tool runs status")
    kweak(RB0, ins('( cd "$REPO" && bash "$QF_WRAPPER" show )'), ("K1", "K7"), "the wrapper run", "the wrapper outside display text")
    kweak(RB0, ins(f'{LIVE} php "$IN_CONTAINER/$QF_TOOL" erase'), "K1", "the switch tool's erase through $QF_TOOL, outside qf_tool",
          "$QF_TOOL in code")
    kweak(RB0, ins('T="$IN_CONTAINER/tools/sales_followup.php"'), "K1", "the switch tool named in code outside its readers",
          "the switch tool named in code outside its readers")
    # K1 (QD28): each of the five switches written outside display text — the act clause alone refuses each, given to a tool
    # no other rule knows, and beside K5's writer or K7's glob where those see the form too
    X = f'{LIVE} php "$IN_CONTAINER/tools/x.php"'
    for sw, how, what in (("quote_fees_enabled", "--key quote_fees_enabled --value 1", "given to set_config's --key"),
                          ("connection_quote_full_enabled", "on connection_quote_full_enabled", "set by a tool's verb"),
                          ("quoted_no_prices_enabled", "off quoted_no_prices_enabled", "set by a tool's verb"),
                          ("connection_quote_enabled", "--key=connection_quote_enabled --value=0", "given to set_config's --key"),
                          ("ai_burst_merge_enabled", "skip ai_burst_merge_enabled", "set by a tool's verb")):
        kweak(RB0, ins(f"{X} {how}"), "K1", f"{sw} written outside display text (QD28)", f"the switch {sw} {what} outside display text")
    kweak(RB0, ins("dxo php -r 'require \"/x/lib/PluginConfig.php\"; PluginConfig::saveOverrides(\"/x\", "
                   "[\"connection_quote_full_enabled\" => \"1\"]);'"), ("K1", "K5"),
          "a saveOverrides naming connection_quote_full_enabled (QD28; K5's writer)",
          "the switch connection_quote_full_enabled named in a settings write outside display text")
    kweak(RB0, ins("dxo php -r 'require \"/x/lib/KycService.php\"; KycService::writeKycFile(\"/x\", [\"quote_fees_enabled\" => \"1\"]);'"),
          ("K1", "K5"), "a writeKycFile naming quote_fees_enabled (QD28; K5's writer)",
          "the switch quote_fees_enabled named in a settings write outside display text")
    kweak(RB0, ins(f'for f in "$IN_CONTAINER"/tools/sales_f*.php; do {LIVE} php "$f" set ai_burst_merge_enabled 0; done'), ("K1", "K7"),
          "set ai_burst_merge_enabled 0 through a glob (K1's act clause; K7's glob)", "the switch ai_burst_merge_enabled set by a tool's verb")
    kweak(RB0, ins(f'for f in "$IN_CONTAINER"/tools/set_c*.php; do {LIVE} php "$f" --key ai_burst_merge_enabled --value 0; done'),
          ("K1", "K7"), "--key ai_burst_merge_enabled through a glob (K1's act clause; K7's glob)",
          "the switch ai_burst_merge_enabled given to set_config's --key")
    REMEDY = one('  echo "  check — is remedied by switching off connection_quote_full_enabled alone', "the summary's remedy") + "\n"
    kweak(REMEDY, REMEDY[:-1] + " | sh\n", ("K1", "K7"), "the summary's remedy piped into sh: its words display text no longer",
          "the switch connection_quote_full_enabled set by a tool's verb outside display text")
    # K1 (QD15): the drain retired — burst-drain in no code, live or on a copy
    kweak(RB0, ins('bash "$REPO/scripts/sales-followup.sh" --check burst-drain >/dev/null'), ("K1", "K7"),
          "a live sales-followup.sh --check burst-drain outside display text", "burst-drain in code")
    kweak(RB0, ins('o="$(qf_php rbx "$PDD_IN" burst-drain)"'), "K1", "burst-drain handed to other code", "burst-drain in code")
    kweak(RB0, ins('sub="$(qf_copy rbx "$P3B_PIN")" && o="$(qf_tool "$sub" --check burst-drain)"'), "K1",
          "5.18.107's drain reading on a copy, refused since the drain retired (QD15)", "burst-drain in code")
    # K2
    ca1 = [l for l in t.split("\n") if re.match(r"  lk_ca1\b", l)]
    if len(ca1) != 1:
        raise SystemExit(f"KEEP CHECK CONTROL: the LK-CA1 call line found {len(ca1)} times")
    kweak(ca1[0] + "\n", "", "K2", "LK-CA1 removed", "LK-CA1 is not called once from qf_after")
    # K3 (V1's line as partR writes it: do_rollback after "this run placed no Part QF quotation")
    V1E = 'this run placed no Part QF quotation"; if do_rollback; then QCV1_RB=ok'
    kweak(V1E, V1E.replace("; if do_rollback", "; qf_rb1; if do_rollback"), "K3", "QF-RB1 called again in V1",
          "V1 runs QF-RB1 or the switch tool before its put-back")
    kweak(V1E, V1E.replace("; if do_rollback", '; sub="$(qf_copy v1x "$P3B_PIN")" && qf_tool "$sub" show >/dev/null; if do_rollback'),
          "K3", "the switch tool run in V1 before its put-back", "V1 runs QF-RB1 or the switch tool before its put-back")
    # K4
    kweak("$cnt('quote_followup_state', \" WHERE k NOT LIKE 'list_last:%'\")", "$cnt('quote_followup_state')", "K4",
          "quote_followup_state counted over every row", "never-fell count is not taken over its rows")
    # K4b (QD5): 5.18.107's one-row acceptance re-added as 5.18.107 had it — its scx line and its elif, read from its own
    # text — and the other ways back to a wider acceptance, of the _schema_checks rows and of the ledger across a rollback
    src = ctx["src_text"].split("\n")
    sx = [l for l in src if l.startswith('  scx="$(printf ')]
    o1 = [l for l in src if l.startswith('  elif [ "$(lk_mg_g1)" = "absent" ] && ')]
    g1 = [l for l in src if l.startswith("lk_mg_g1() { ")]
    if len(sx) != 1 or len(o1) != 1 or len(g1) != 1:
        raise SystemExit(f"KEEP CHECK CONTROL (K4b): 5.18.107's one-row branch is not found once in its own text "
                         f"({len(sx)}, {len(o1)}, {len(g1)})")
    RD, EQ = "  " + K4B_READ + "\n", one("  " + K4B_EQ, "the exact equality") + "\n"
    A4 = "accepts the _schema_checks rows other than by exact equality"
    kweak(RD + EQ, RD + sx[0] + "\n" + EQ + o1[0] + "\n", "K4b", "5.18.107's one-row acceptance re-added (QD5)", A4)
    kweak("lk_rows_judge() {\n", g1[0] + "\nlk_rows_judge() {\n", "K4b", "5.18.107's lk_mg_g1 defined again",
          "lk_mg_g1 or db_mig107 in the code")
    kweak(EQ, EQ.replace('if [ "$sca" = "$scb" ]', 'if [ -n "$sca" ]'), "K4b", "any _schema_checks rows accepted",
          "exact equality of the _schema_checks rows found 0 times")
    kweak(EQ, EQ + '  elif [ -n "$sca" ]; then note "$c the _schema_checks rows changed $w — a note"\n', "K4b",
          "a changed _schema_checks row said in a note", A4)
    EL = one("  " + K4B_ELSE, "the exact equality's FAIL")
    kweak(EL, EL.replace("  else bad ", "  else note ", 1), "K4b", "the FAIL turned into a note", A4)
    kweak("  " + DBJ_SAME + "\n", '  local mg="same"; [ "$bl" = "$nl" ] || [ "$1" = "RB" ] || mg="other"\n', "K4b",
          "the ledger allowed to move across a rollback", "does not judge the migration ledger the same in every mode")
    RB7 = '"$DBS_RB" "across the rollback" strict'
    kweak(RB7, RB7 + " either", "K4b", "RB's call given 5.18.107's sixth word", "no sixth word")
    kweak(RB7, RB7.replace("strict", "loose"), "K4b", "RB's call made loose", "R7 strict and loose, RB strict")
    # K5: each detector form in code
    kweak(RB0, ins("printf '%s' \"<?php PluginConfig::saveOverrides(\\$d, ['followup_enabled' => '0']);\" | docker exec -i \"$CONTAINER\" php"),
          "K5", "a saveOverrides in a printf piped into docker exec php", W5)
    kweak(RB0, ins("dxo php -r 'require \"/x/lib/KycService.php\"; KycService::writeKycFile(\"/x\", []);'"), "K5", "a writeKycFile call", W5)
    kweak(RB0, ins("dxo php -r '$s = SqliteStore::create(\"'\"$PDD_IN\"'\"); $s->save(\"kyc_config.json\", []);'"), "K5",
          "a ->save of kyc_config.json on the live data folder", W5)
    q6 = [l for l in t.split("\n") if "ucrm_quote_organization_id" in l and "--value disabled" in l and 'DN_DATA_DIR="$d"' in l]
    if len(q6) != 1:
        raise SystemExit(f"KEEP CHECK CONTROL (K5): Q-CA6's run found {len(q6)} times")
    kweak(q6[0], q6[0].replace('DN_DATA_DIR="$d"', 'DN_DATA_DIR="$PDD_IN"'), "K5", "Q-CA6's set_config run pointed at $PDD_IN",
          "Q-CA6's throwaway set_config run found 0 times")
    kweak(q6[0], q6[0] + f'; {LIVE} php "$IN_CONTAINER/tools/set_config.php" --key followup_enabled --value 0 >/dev/null', "K5",
          "a second set_config run hidden on Q-CA6's line", N5)
    kweak(RB0, ins('bash "$REPO/scripts/sales-followup.sh" off chase'), ("K1", "K5", "K7"),
          "the switch tool's off, run live (K1: named outside its readers; K5: a writer; K7: a script run from a variable path)", W5)
    kweak(RB0, ins(f'SC="$IN_CONTAINER/tools/set_config.php"; {LIVE} php "$SC" --key followup_enabled --value 0'), "K5",
          "set_config run through a variable", N5)
    kweak(RB0, ins(f'( grep -q . /dev/null; DEST="$IN_CONTAINER"; {LIVE} php "$DEST/tools/set_config.php" --key followup_enabled --value 0 )'),
          "K5", "set_config run on a line that also greps (the reader is per occurrence)", N5)
    kweak(RB0, ins(f'EXPECTED_CHANGED="$EXPECTED_CHANGED"; {LIVE} php "$IN_CONTAINER/tools/set_config.php" --key followup_enabled --value 0'),
          "K5", "set_config run on a line that begins as EXPECTED_CHANGED's", N5)
    kweak(RB0, ins('RB_ZZ="$RB_ZZ php -f /x/tools/set_config.php -- --key followup_enabled --value 0"; docker exec "$CONTAINER" $RB_ZZ'),
          ("K5", "K7"), "a run disguised as an RB failure label", N5)
    # the tokenizer's own controls: output that leaves the terminal is code — a substitution, a pipe, tee, a file
    kweak(RB0, ins('note "RB108 $(docker exec "$CONTAINER" php "$IN_CONTAINER/tools/set_config.php" --key followup_enabled --value 0)"'),
          "K5", "a writer inside a command substitution in display text", W5)
    FEES_ON, FULL_ON = ctx["h_steps"][0] + "\n", ctx["h_steps"][1] + "\n"
    kweak(FEES_ON, FEES_ON[:-1] + " | sh\n", ("K5", "K7"), "QF_FEES_ON_CMD echoed into sh", "QF_FEES_ON_CMD expanded in code")
    kweak(RB0, ins('echo "$QF_FULL_OFF_CMD" | tee -a /dev/null | bash'), ("K5", "K7"), "QF_FULL_OFF_CMD echoed through tee into bash",
          "QF_FULL_OFF_CMD expanded in code")
    kweak(RB0, ins('echo "$QF_FEES_OFF_CMD" > "$OUT/x.sh"'), "K5", "QF_FEES_OFF_CMD echoed into a file", "QF_FEES_OFF_CMD expanded in code")
    # K5: the named display variables at their printing sites — pb_para's off and repair loops, the owner's steps, rb_pre108
    kq = ("      case \"$k\" in connection_quote_full_enabled) printf '\\n      %s' \"$QF_FULL_OFF_CMD\" ;; *) printf '\\n      %s' "
          "\"$QF_FEES_OFF_CMD\" ;; esac")
    kweak(kq, kq.replace("printf '\\n      %s' \"$QF_FULL_OFF_CMD\"", '"$QF_FULL_OFF_CMD"'), "K5", "QF_FULL_OFF_CMD as a command word",
          "QF_FULL_OFF_CMD expanded as a command word")
    kweak(kq, kq.replace("printf '\\n      %s' \"$QF_FEES_OFF_CMD\"", 'eval "$QF_FEES_OFF_CMD"'), ("K5", "K7"), "QF_FEES_OFF_CMD in eval",
          "QF_FEES_OFF_CMD expanded in eval")
    kr = kq.replace("      case", "           case", 1).replace("_OFF_CMD", "_REPAIR_CMD")
    kweak(kr, kr.replace("printf '\\n      %s' \"$QF_FULL_REPAIR_CMD\"", '"$QF_FULL_REPAIR_CMD"'), "K5",
          "QF_FULL_REPAIR_CMD as a command word", "QF_FULL_REPAIR_CMD expanded as a command word")
    kweak(kr, kr.replace("printf '\\n      %s' \"$QF_FEES_REPAIR_CMD\"", 'sh -c "$QF_FEES_REPAIR_CMD"'), ("K5", "K7"),
          "QF_FEES_REPAIR_CMD in sh -c", "QF_FEES_REPAIR_CMD expanded in sh -c or bash -c")
    kweak(FEES_ON, '  sh -c "$QF_FEES_ON_CMD"\n', ("K5", "K7"), "QF_FEES_ON_CMD in sh -c", "QF_FEES_ON_CMD expanded in sh -c or bash -c")
    kweak(FULL_ON, '  bash -c "$QF_FULL_ON_CMD"\n', ("K5", "K7"), "QF_FULL_ON_CMD in bash -c", "QF_FULL_ON_CMD expanded in sh -c or bash -c")
    RS0 = '    echo "      $QF_RESTORE_CMD"   # printed, never run (RB108)\n'
    kweak(RS0, '    X="$QF_RESTORE_CMD"; echo "      $X"   # printed, never run (RB108)\n', "K5",
          "QF_RESTORE_CMD through another assignment", "QF_RESTORE_CMD expanded in code")
    kweak(RB0, ins('printf -vX \'%s\' "$QF_FULL_REPAIR_CMD"; $X'), ("K5", "K7"), "QF_FULL_REPAIR_CMD through printf -vX, then run",
          "QF_FULL_REPAIR_CMD expanded in code")
    # (review 3) a group's output, glued and both-stream redirections: display text that leaves the terminal is code
    kweak(RB0, ins('{ echo "$QF_FULL_OFF_CMD"; } | sh'), ("K5", "K7"), "QF_FULL_OFF_CMD echoed in a { } group piped into sh",
          "QF_FULL_OFF_CMD expanded in code")
    kweak(RB0, ins('if true; then echo "$QF_FEES_OFF_CMD"; fi > "$OUT/x.sh"'), "K5",
          "QF_FEES_OFF_CMD echoed in an if whose output goes to a file", "QF_FEES_OFF_CMD expanded in code")
    kweak(RB0, ins('( echo "$QF_RESTORE_CMD" ) | tee /dev/null'), "K5", "QF_RESTORE_CMD echoed in a subshell piped into tee",
          "QF_RESTORE_CMD expanded in code")
    kweak(RB0, ins('while false; do echo "$QF_FEES_ON_CMD"; done >> "$OUT/x"'), "K5",
          "QF_FEES_ON_CMD echoed in a loop whose output is appended to a file", "QF_FEES_ON_CMD expanded in code")
    kweak(RB0, ins('case "$MODE" in *) echo "$QF_FULL_ON_CMD" ;; esac > "$OUT/x"'), "K5",
          "QF_FULL_ON_CMD echoed in a case whose output goes to a file", "QF_FULL_ON_CMD expanded in code")
    kweak(RB0, ins('echo "$QF_FULL_OFF_CMD">"$OUT/x.sh"'), "K5", "QF_FULL_OFF_CMD echoed into a file, the redirection glued",
          "QF_FULL_OFF_CMD expanded in code")
    kweak(RB0, ins('echo "$QF_FULL_REPAIR_CMD" 1>>"$OUT/x"'), "K5", "QF_FULL_REPAIR_CMD appended to a file through 1>>",
          "QF_FULL_REPAIR_CMD expanded in code")
    kweak(RB0, ins('echo "$QF_FEES_REPAIR_CMD" &> "$OUT/x"'), "K5", "QF_FEES_REPAIR_CMD echoed into a file through &>",
          "QF_FEES_REPAIR_CMD expanded in code")
    kweak(RB0, ins('echo "$QF_FEES_OFF_CMD" &>"$OUT/x"'), "K5", "QF_FEES_OFF_CMD echoed into a file through &>, glued",
          "QF_FEES_OFF_CMD expanded in code")
    # (review 3) a shell line is skipped by its mask, never by its raw prefix
    kweak(RB0, ins('//usr/bin/env docker exec "$CONTAINER" php "$IN_CONTAINER/tools/set_config.php" --key followup_enabled --value 0'),
          "K5", "set_config run on a line beginning //usr/bin/env", N5)
    # K5 (QD14, QD15, QD24, QD25): each variable assigned once, whole, in its known form; only partDV's; none of 5.18.107's
    RS = one("QF_RESTORE_CMD=", "QF_RESTORE_CMD's assignment")
    FON = one("  QF_FULL_ON_CMD=", "QF_FULL_ON_CMD's assignment")
    EON = one("  QF_FEES_ON_CMD=", "QF_FEES_ON_CMD's assignment")
    FOF = one("  QF_FULL_OFF_CMD=", "QF_FULL_OFF_CMD's assignment")
    FRP = one("  QF_FULL_REPAIR_CMD=", "QF_FULL_REPAIR_CMD's assignment")
    ERP = one("  QF_FEES_REPAIR_CMD=", "QF_FEES_REPAIR_CMD's assignment")
    kweak(RS + "\n", RS + "\n" + 'QF_RESTORE_CMD+=" && bash $QF_WRAPPER off chase"\n', ("K1", "K5", "K7"), "QF_RESTORE_CMD changed by +=",
          "QF_RESTORE_CMD is assigned 2 times")
    kweak(FON + "\n", FON + "\n" + FON + "\n", "K5", "QF_FULL_ON_CMD assigned twice", "QF_FULL_ON_CMD is assigned 2 times")
    kweak(EON + "\n", EON + "\n" + '  X_OFF_CMD="docker exec -u $DB_OWNER -e DN_DATA_DIR=$PDD_IN $CONTAINER php '
          '$IN_CONTAINER/tools/set_config.php --key followup_enabled --value 0"\n', "K5",
          "a display variable added to the script but not to the list", W5)
    kweak(FOF, FOF.replace("--value 0", "--value 1"), "K5", "QF_FULL_OFF_CMD turning connection_quote_full_enabled on (QD14)",
          "QF_FULL_OFF_CMD does not hold its command")
    kweak(EON, EON.replace("--key quote_fees_enabled", "--key connection_quote_full_enabled"), "K5",
          "QF_FEES_ON_CMD on the full switch, first (§QF.16 step 5's order, QD24)", "QF_FEES_ON_CMD does not hold its command")
    kweak(FRP, FRP.replace(' DN_VAULT_FILE=\\"\\$d/vault.json\\"', ""), "K5",
          "QF_FULL_REPAIR_CMD without a vault of its own: the live vault refreshed from a tree with no configuration (QD14)",
          "QF_FULL_REPAIR_CMD does not hold its command")
    kweak(ERP, ERP.replace("archive $EXPECTED_PLUGIN_COMMIT ", "archive $BASELINE_COMMIT "), "K5",
          "QF_FEES_REPAIR_CMD from 771a3c1's tree, whose set_config does not manage the key (QD14)",
          "QF_FEES_REPAIR_CMD does not hold its command")
    kweak(RS, RS.replace("qf-wording-restore.sh", "tax-wording-restore.sh"), "K5",
          "QF_RESTORE_CMD running the restore of the texts of before 11 Dec (QD25)", "QF_RESTORE_CMD does not hold its command")
    kweak(FON + "\n", FON + "\n" + '  K_ON_CMD="docker exec -u $DB_OWNER -e DN_DATA_DIR=$PDD_IN $CONTAINER php '
          "$IN_CONTAINER/tools/set_config.php --key quoted_no_prices_enabled --value 1 2>&1 | sed '/^  AI SETTINGS\\$/,\\$d' "
          '$(LOGW seton-quoted_no_prices_enabled)"\n', ("K1", "K5"), "5.18.107's K_ON_CMD back in owner_cmds (QD24)",
          "K_ON_CMD, a retired display variable")
    kweak(RB0, ins('echo "      $BD_DRAIN_CMD"'), "K5", "5.18.107's drain reading printed again (QD15)",
          "BD_DRAIN_CMD, a retired display variable")
    # K5b (QD24): §QF.16's names and amounts, and the pin's fee products read off Git, nowhere in the text
    S1 = one('  echo "                    1. The surcharge: the one uCRM surcharge §QF.16 step 1 gives', "the owner's step 1") + "\n"
    kweak(S1, S1.replace("the one uCRM surcharge §QF.16 step 1 gives", "the uCRM surcharge Support Charges"), "K5b",
          "a product name printed in the owner's steps", "'Support Charges' in the text")
    kweak(RB0, ins('note "RB108 the new plan is priced 285,185 a month"'), "K5b", "an amount printed in a note", "'285,185' in the text")
    kweak(RB0, "# Residential (up to 350 Mbps) – existing customers\n" + RB0, "K5b", "a plan name in a comment",
          "'Residential (up to 350 Mbps)' in the text")
    kweak(RB0, ins('note "regulatory fee"'), "K5b", "a fee product the pin's catalogue names (read off Git), in other letters",
          "'Regulatory Fee' in the text")
    # K6
    na = [l for l in t.split("\n") if l.startswith('  NA_G1="$(qf_php na "$sub/code" "$sub" ')]
    if len(na) != 1:
        raise SystemExit(f"KEEP CHECK CONTROL (K6): NA-G1's call found {len(na)} times")
    kweak(na[0], na[0].replace('"$sub/code" "$sub"', '"$sub/code" "$PDD_IN"'), "K6",
          "the list probe pointed at the live data folder (its plugin.sqlite3, the live book)", "qf_php na is not given a copy")
    kweak("        " + NA_REFUSAL + "\n", "", "K6", "the list probe's path check removed", "first statement does not refuse")
    kweak('  o="$(qf_php trial "$sub/code" "$sub" "$MIG107_LAST")"', '  o="$(qf_php trial "$sub/code" "$PDD_IN" "$MIG107_LAST")"',
          "K6", "the trial called on the live book", "qf_php trial is not given a copy")
    g2 = [l for l in t.split("\n") if l.startswith('  sub="$(qf_copy g2 "$P3B_PIN")" || stop ')]
    if len(g2) != 1:
        raise SystemExit(f"KEEP CHECK CONTROL (K6): QF-G2's copy found {len(g2)} times")
    kweak(g2[0], g2[0].replace('sub="$(qf_copy g2 "$P3B_PIN")"', 'sub="$PDD_IN"'), "K6", "the trial's copy replaced by the live data folder",
          "the copy qf_php trial reads is not qf_copy's")
    NOTES = "    case 'notes':  // notes ROOT DIR — QF-N1, QF-N2, QF-N4, QF-N7 on the copy in DIR (its settings copies beside it)\n"
    NEG092 = ("    case 'neg092': // neg092 ROOT DIR — 092's own negative control on a fourth copy, 5.18.107's\n"
              "        [$root, $dir] = $a;\n"
              "        foreach (['StoreInterface', 'MigrationRunner'] as $l) require_once $root . '/lib/' . $l . '.php';\n"
              "        $p = $rw($dir . '/plugin.sqlite3');\n"
              "        (new MigrationRunner($p, $dir . '/m3', $dir . '/m3.log'))->run();\n"
              "        break;\n\n")
    kweak(NOTES, NEG092 + NOTES, "K6", "5.18.107's neg092 mode back in QF_PHP, running a MigrationRunner (QD5)",
          "the modes running a MigrationRunner are")
    # K7 (review 2): the constructs that hide a run, and the one exception held exact
    kweak(RB0, ins(f'x=QF_TOOL; {LIVE} php "$IN_CONTAINER/${{!x}}" off chase'), "K7", "the switch tool through an indirect expansion",
          "an indirect expansion ${!…} in code")
    kweak(RB0, ins(f"{LIVE} sh -c 'php \"$1\"/tools/sales_f*.php off chase' _ \"$IN_CONTAINER\""), "K7",
          "the switch tool through a glob inside sh -c", "a glob in a tools/ or scripts/ path in code")
    kweak(RB0, ins('v=QF_FULL_OFF_CMD; eval "${!v}"'), "K7", "a display variable run through ${!v} and eval",
          "an indirect expansion ${!…} in code")
    kweak(RB0, ins("dxo php -r '$c = \"PluginConfig\"; call_user_func([$c, base64_decode(\"c2F2ZU92ZXJyaWRlcw==\")], \"/x\", []);'"), "K7",
          "a writer reached through call_user_func, its name encoded", "call_user_func in code")
    kweak(RB0, ins("dxo php -r '$s = SqliteStore::create(\"/x\"); $f = \"kyc_config.json\"; $s->save($f, []);'"), "K7",
          "a ->save of kyc_config.json through a variable", "a ->save( whose file name is a variable in code")
    kweak(RB0, ins('bash "$OUT/x.sh"'), "K7", "a script run from a variable path", "a script run from a variable path in code")
    kweak(RB0, ins('bash "$REPO/scripts/deploy-hybrid2.sh"'), "K7", "the put-back's exception is exact (another script)",
          "a script run from a variable path in code")
    kweak(RB0, ins('bash "$REPO/scripts/deploy-hybrid.sh"2'), "K7", "the put-back's exception is a whole word (a suffix after it)",
          "a script run from a variable path in code")
    kweak(RB0, ins('eval "$(cat /dev/null)"'), "K7", "eval", "eval in code")
    kweak(RB0, ins('if ! command eval "$OUT"; then :; fi'), "K7", "eval after ! and command", "eval in code")
    kweak(RB0, ins('source "$OUT/x.sh"'), "K7", "a file sourced", "a file sourced in code")
    kweak(RB0, ins('case "$MODE" in *) . "$OUT/x.sh" ;; esac'), "K7", "a file sourced with ., after a case pattern",
          "a file sourced in code")
    kweak(RB0, ins('bash < "$OUT/x.sh"'), "K7", "a shell reading a script from a redirection",
          "a shell reading a script from a redirection in code")
    kweak(RB0, ins('cat "$OUT/x.sh" | bash'), "K7", "a shell reading a pipe", "a shell reading a pipe in code")
    kweak(RB0, ins(f'T=x.php; {LIVE} php "$IN_CONTAINER/tools/$T" off chase'), "K7", "a file name under tools/ held in a variable",
          "a file name under tools/ or scripts/ held in a variable in code")
    kweak(RB0, ins(f'{LIVE} php -f /x/tools/x.php'), "K7", "php -f", "php -f in code")
    kweak(RB0, ins("dxo php -r '$m = \"writeKycFile\"; KycService::$m(\"/x\", []);'"), "K7", "a writer named as a string",
          "a writer named as a string in code")
    kweak(RB0, ins("printf -v X '%s' x"), "K7", "printf -v", "printf -v in code")
    # (review 4) a group's output decided after its closer; standard error to a file beside >&2; exec redirecting
    kweak(RB0, ins('{ echo "$QF_FULL_OFF_CMD"; } 2>&1 | tee "$OUT/x.sh"'), "K5", "QF_FULL_OFF_CMD in a group, 2>&1 then a pipe into tee",
          "QF_FULL_OFF_CMD expanded in code")
    kweak(RB0, ins('{ echo "$QF_FEES_OFF_CMD"; } 2>/dev/null >"$OUT/x.sh"'), "K5", "QF_FEES_OFF_CMD in a group, 2>/dev/null then a file",
          "QF_FEES_OFF_CMD expanded in code")
    kweak(RB0, ins('while false; do echo "$QF_FEES_ON_CMD"; done < /dev/null | tee "$OUT/x.sh"'), "K5",
          "QF_FEES_ON_CMD in a loop reading a file, then a pipe into tee", "QF_FEES_ON_CMD expanded in code")
    kweak(RB0, ins('echo "$QF_FULL_ON_CMD" 2>"$OUT/x.sh" >&2'), "K5", "QF_FULL_ON_CMD sent after standard error into a file",
          "QF_FULL_ON_CMD expanded in code")
    kweak(RB0, ins('{ echo "$QF_FULL_REPAIR_CMD" >&2; } 2>"$OUT/x.sh"'), "K5",
          "QF_FULL_REPAIR_CMD to standard error, a group sending it to a file", "QF_FULL_REPAIR_CMD expanded in code")
    kweak(RB0, ins('{ echo "$QF_RESTORE_CMD"; } >&23'), "K5", "QF_RESTORE_CMD in a group sent to descriptor 23",
          "QF_RESTORE_CMD expanded in code")
    kweak(RB0, ins('exec 9>&1 >"$OUT/x.sh"; echo "$QF_FULL_OFF_CMD"; exec >&9 9>&-'), "K7", "the script's output sent to a file by exec",
          "exec redirecting the script's output in code")
    # (review 4) a line skipped only in a PHP heredoc, the whole line H
    kweak(RB0, ins(f"dxo php -r '$x = 1;\n// x'; {LIVE} php \"$IN_CONTAINER/tools/set_config.php\" --key followup_enabled --value 0"),
          "K5", "a run after a quoted string closed on a line beginning //", N5)
    kweak(RB0, ins(f"{LIVE} sh -c '\n//usr/bin/env php \"$1/tools/set_config.php\" --key followup_enabled --value 0\n' _ \"$IN_CONTAINER\""),
          "K5", "a run in a shell's quoted string, on a line beginning //", N5)
    kweak(RB0, ins('docker exec -i "$CONTAINER" sh <<\'EOS\'\n//usr/bin/env php /x/tools/set_config.php --key followup_enabled --value 0\nEOS'),
          ("K5", "K7"), "a heredoc read by a shell, its line beginning //", "a shell reading a script from a redirection in code")
    # (review 4) sourcing and eval as command words, quotes removed; inside a shell's literal command string
    kweak(RB0, ins('bash <<\'EOS\'\n. "$OUT/x.sh"\nEOS'), "K7", "a file sourced in a heredoc read by bash",
          "a shell reading a script from a redirection in code")
    kweak(RB0, ins('"source" "$OUT/x.sh"'), "K7", "source quoted", "eval, source or . run as a command in code")
    kweak(RB0, ins('if . "$OUT/x.sh"; then :; fi'), "K7", "a file sourced with . after if", "eval, source or . run as a command in code")
    kweak(RB0, ins('command . "$OUT/x.sh"'), "K7", "a file sourced with . after command", "eval, source or . run as a command in code")
    kweak(RB0, ins('e\\val "$OUT"'), "K7", "eval spelled with a backslash", "eval, source or . run as a command in code")
    kweak(RB0, ins(f"{LIVE} sh -c '. \"$1\"' _ \"$OUT/x.sh\""), "K7", "a file sourced inside sh -c's literal string",
          "a file sourced or a string run inside a shell's command string in code")
    # (review 4) a shell reading a script, by any path, after options, from <, << or <<<, or anywhere in a piped command
    kweak(RB0, ins('bash -s < "$OUT/x.sh"'), "K7", "bash -s reading a file", "a shell reading a script from a redirection in code")
    kweak(RB0, ins('bash <<<"$(cat "$OUT/x.sh")"'), "K7", "bash reading a here-string", "a shell reading a script from a redirection in code")
    kweak(RB0, ins('cat "$OUT/x.sh" | /bin/sh'), "K7", "a pipe into /bin/sh", "a shell reading a pipe in code")
    kweak(RB0, ins('cat "$OUT/x.sh" | docker exec -i "$CONTAINER" sh'), "K7", "a pipe into a shell in the container",
          "a shell reading a pipe in code")
    # (review 4) case patterns spelled as keywords; a function's body; a command inside an arithmetic expansion
    kweak(RB0, ins('while false; do\n  echo "$QF_FULL_OFF_CMD"\n  case "$MODE" in\n    if) : ;;\n  esac\ndone | tee "$OUT/x.sh"'), "K5",
          "QF_FULL_OFF_CMD in a piped loop holding a case pattern spelled if", "QF_FULL_OFF_CMD expanded in code")
    kweak(RB0, ins('function g { echo "$QF_FEES_OFF_CMD"; } | tee "$OUT/x"'), "K5", "QF_FEES_OFF_CMD in a function body piped into tee",
          "QF_FEES_OFF_CMD expanded in code")
    kweak(RB0, ins(f'note "x $(( $({LIVE} php "$IN_CONTAINER/tools/set_config.php" --key followup_enabled --value 0 >/dev/null; echo 0) ))"'),
          "K5", "a writer inside a command substitution inside an arithmetic expansion in display text", W5)
    # (review 5) a shell by its program: positional arguments before the redirection, a runner, a process substitution
    kweak(RB0, ins('docker exec -i "$CONTAINER" sh -s -- "$IN_CONTAINER" <<\'PHP\'\n//usr/bin/env php "$1/tools/set_config.php" --key followup_enabled --value 0\nPHP'),
          ("K5", "K7"), "a heredoc delimited PHP read by sh -s -- with an argument", "a shell reading a script from a redirection in code")
    kweak(RB0, ins('sh -s "$IN_CONTAINER" < "$OUT/x.sh"'), "K7", "sh -s with an argument reading a file",
          "a shell reading a script from a redirection in code")
    kweak(RB0, ins('bash <(cat "$OUT/x.sh")'), "K7", "bash running a process substitution", "a shell reading a script from a redirection in code")
    # (review 5) a case pattern's ( on the case's own line
    kweak(RB0, ins('{ echo "$QF_FULL_OFF_CMD"; case "$MODE" in (a) : ;; esac; } | tee "$OUT/x.sh"'), "K5",
          "QF_FULL_OFF_CMD in a piped group holding a one-line case with a ( pattern", "QF_FULL_OFF_CMD expanded in code")
    # (review 5) a PHP heredoc's lines skipped only when quoted, read by cat, and holding no ?>
    kweak(RB0, ins(f'XX_PHP="$(cat <<PHP\n// $({LIVE} php "$IN_CONTAINER/tools/set_config.php" --key followup_enabled --value 0 >/dev/null)\nPHP\n)"'),
          "K5", "a run in an unquoted PHP heredoc's comment line", N5)
    kweak(RB0, ins('XX_PHP="$(cat <<\'PHP\'\n// nothing ?><?php KycService::writeKycFile("/x", []);\nPHP\n)"'), "K5",
          "a writer after ?> on a PHP comment line", W5)
    # (review 5) a shell's -c string after clustered options or --
    kweak(RB0, ins('dxo sh -ec \'. "$1"\' _ "$OUT/x.sh"'), "K7", "a file sourced in sh -ec's string",
          "a file sourced or a string run inside a shell's command string in code")
    kweak(RB0, ins("bash -c -- '. ./s.sh'"), "K7", "a file sourced in bash -c --'s string",
          "a file sourced or a string run inside a shell's command string in code")
    # (review 5) the command word after $'…', a leading redirection and time -p; exec after command
    kweak(RB0, ins('$\'source\' "$OUT/x.sh"'), "K7", "source spelled $'source'", "eval, source or . run as a command in code")
    kweak(RB0, ins("$'\\x2e' \"$OUT/x.sh\""), "K7", ". spelled $'\\x2e'", "eval, source or . run as a command in code")
    kweak(RB0, ins('2>/dev/null . "$OUT/x.sh"'), "K7", "a file sourced after a leading redirection", "eval, source or . run as a command in code")
    kweak(RB0, ins('time -p . "$OUT/x.sh"'), "K7", "a file sourced after time -p", "eval, source or . run as a command in code")
    kweak(RB0, ins('command exec >"$OUT/x.sh"; echo "$QF_FULL_OFF_CMD"; command exec >/dev/tty'), "K7",
          "the script's output sent to a file by command exec", "exec redirecting the script's output in code")
    if set(RULES) - proved:
        raise SystemExit(f"KEEP CHECK CONTROL: no weakened copy proves {sorted(set(RULES) - proved)} by its own message")
    print(f"  keep check: K1–K7 with K4b and K5b ({len(DISPLAY_VARS)} named display variables, {len(SWITCHES)} switches never "
          f"written); {n_ctl[0]} weakened copies, each refused by exactly the checks named for it and by the rule it is for — "
          "every rule proved by one")

    # (review 5) the controls that must pass: shapes a derivation may need, each once refused by an earlier checker; and
    # (QD28) switch writes named in words, in display text
    n_pass = 0
    for line, what in (('say_q() { echo "  $QF_FULL_OFF_CMD" >&2; }', "a function whose first command prints to standard error"),
                       ('say_q() { echo "  $QF_FULL_OFF_CMD" 2>"$OUT/e"; }', "a function whose first command sends its errors to a file"),
                       ('if ( true ) then echo "  $QF_FULL_OFF_CMD" 2>"$OUT/e"; fi', "an if whose condition is a subshell"),
                       ('{ echo "$QF_FULL_OFF_CMD"; } >&2', "a group printed to standard error"),
                       ('printf "%s" "$x" | grep -c sh', "a pipe into grep looking for the word sh"),
                       ('printf "%s" "$x" | sed "s/-/ dash /g"', "a pipe into sed whose text holds the word dash"),
                       ('grep -c bash < "$OUT/f"', "a grep for the word bash reading a file"),
                       ('printf x | docker exec -i "$CONTAINER" sh -c \'cat > "$1"\' _ f', "a pipe into a container's sh -c 'cat'"),
                       ('exec 3>&1', "exec keeping a copy of standard output"), ('exec 3>&-', "exec closing a descriptor"),
                       ('FIND_ARGS=(. -type f -name "*.php")', "an array beginning with ."), ('ROLES=(source target)', "an array holding source"),
                       ('command -v source >/dev/null', "command -v asking for source"),
                       ('X="$(case "$MODE" in (a) echo 1 ;; esac)"', "a ( case pattern inside a command substitution"),
                       ('case "$MODE" in a|b) sh -c \'true\' ;; esac', "a case pattern's alternatives before sh -c"),
                       ('n=$((${#x}+1)); m=$(( x > 0 ? 1 : 0 ))', "arithmetic with a length and a ternary"),
                       ('note "RB108 off connection_quote_full_enabled first, then set quote_fees_enabled 0 — words, never run"',
                        "a note naming switch writes in words (QD28: display text)"),
                       ('echo "      --key quote_fees_enabled --value 0" >&2', "a printed --key, to standard error (QD28: display text)"),
                       ('printf \'\\n      %s\' "$QF_FEES_REPAIR_CMD"', "a display variable printed by printf, as pb_para prints it")):
        got = keep_check(doc.t.replace(RB0, ins(line)), names)
        if got:
            raise SystemExit(f"KEEP CHECK PASS CONTROL ({what}): refused: {got[:3]}")
        n_pass += 1
    print(f"  keep check pass controls: {n_pass} legitimate shapes, none refused")

    # the run's folder (DS3-fix1, carried): made in the main shell before any subshell reads it — weakened copies
    print("  folder check: " + folder_check(t))

    def fweak(old, new, tag, name):
        if t.count(old) != 1:
            raise SystemExit(f"FOLDER CHECK CONTROL: its anchor is found {t.count(old)} times: {old[:100]!r}")
        try:
            folder_check(t.replace(old, new))
        except SystemExit as e:
            if tag in str(e) and name in str(e):
                return
            raise SystemExit(f"FOLDER CHECK CONTROL: the weakened copy ({name}) was refused for another reason: {str(e)[:300]}")
        raise SystemExit(f"FOLDER CHECK CONTROL: a weakened copy passed ({tag}, {name})")

    fweak(RB0, "", "(B)", "rb_pre108")
    fweak('  [ -n "$CIH_BASE" ] || return 1   # never cih_init here: vn_book_copy runs in $( … ) (cih_main)\n', "  cih_init || return 1\n",
          "(A)", "vn_book_copy")
    qa = 'qf_after() {\n  local inst="$1" sub o n v bad j\n'
    qa_main = "  cih_main || true   # the run's folder, made in this shell before the readings on copies below, which run in $( … ) (DS3-fix1)\n"
    fweak(qa + qa_main, qa, "(B)", "qf_after")
    print("  folder check control: three weakened copies, each refused for its own reason")
