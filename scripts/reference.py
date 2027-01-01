#!/usr/bin/env python3
"""reference.py — writes docs/reference.md: every public call, record, enum and constant, by module, from the comments in the code.

    python3 scripts/reference.py             writes the page
    python3 scripts/reference.py --check     the gate: the page is current, nothing public is without a comment, and every name that the
                                             guides and the README use is on the page

Public is what begins with hada_, Hada or HADA_. The modules come in the order of [lib] in cyrius.cyml. The way of it is kiran's
(scripts/reference.py there).
"""
import glob, os, re, sys

os.chdir(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
PAGE = "docs/reference.md"
ATTRIBUTE = re.compile(r"#(must_use|pure|inline|derive|ifdef|ifndef|endif|else|define|skip)\b")
PUBLIC = re.compile(r"(?:(?:public )?fn (hada_\w+)|(?:struct|enum) (Hada\w+)|const (HADA_\w+))")

# Records that only hada works with: no call takes one or gives one back. What they are to be called is settled in phase 11.3.
OWN = {"HadaWay", "HadaStage", "HadaBlockWork", "HadaHand", "HadaPacking", "HadaLooks", "HadaRuleField", "HadaBundling", "HadaCrowd", "HadaSeen", "HadaNames",
       "HadaWatch", "HadaTexelWork", "HadaSight", "HadaRun"}

HEAD = """# All calls

Every public call, record, enum and constant of hada, by the module that has it: {calls} calls, {records} records, {enums} enums and {consts} constants. This page is written from the comments in the code by
[`scripts/reference.py`](../scripts/reference.py). To begin with, see [a whole folder](guides/a-whole-folder.md), [textures in kiran](guides/in-an-engine.md), [the library from a
program](guides/from-a-program.md), [a texture in another program](guides/in-another-program.md) and [writing a texture](guides/writing-a-texture.md).

- **"An error code"** is a `HadaErrorCode`: `HADA_ERR_NONE`, which is 0, or what went wrong. `hada_error_text` has the words for it. A call that fails changes nothing.
- **`…_init` before, `…_drop` behind.** A record that has both is a new one only after its `_init`, and its `_drop` frees what it holds. "Which holds nothing yet" means a record fresh from its `_init`.
- **A record without an `_init`** is filled by the call that its comment names, such as `hada_options`. Whoever fills one by hand clears it with `memset` first, as later versions may have more fields.
- **A kind** is a `HadaKind`. It says what an image holds, and is never guessed ([why](adr/0008-the-kind-decides.md)).
- **What begins with `_hada`** belongs to hada alone, and isn't here. It can change in any version.

| Module | What it is for | Calls |
|---|---|---|
"""


def modules():
    """The modules of [lib], in their order."""
    part = re.search(r"(?m)^\[lib\]\nmodules = \[([^\]]*)^\]", open("cyrius.cyml", encoding="utf-8").read())
    return re.findall(r'"src/([^"]+)\.cyr"', part[1])


def module(name):
    """The comment at the top of a module, and its public parts as they stand in the code, without what is in functions: [(name, what
    sort, whether it has a comment, the text)]."""
    lines = open(f"src/{name}.cyr", encoding="utf-8").read().split("\n")
    top, parts, seen, n = [], [], set(), 0
    while lines[n].startswith("#") and not ATTRIBUTE.match(lines[n]):
        top.append(lines[n][2:])
        n += 1
    top[0] = re.sub(r"^\S+\.cyr — ", "", top[0])
    above = []
    while n < len(lines):
        line = lines[n]
        if line.startswith("#"):
            if not ATTRIBUTE.match(line) and not line.startswith("# ──"):
                above.append(line)
        elif m := PUBLIC.match(line):
            end = n
            if m[1]:
                while "{" not in re.sub(r'"[^"]*"', "", lines[end]):
                    end += 1
                body = lines[n:end] + [re.sub(r" \{.*", "", lines[end])]
            elif m[2]:
                while not re.search(r"\}\s*(#.*)?$", lines[end]):
                    end += 1
                body = lines[n:end + 1]
            else:
                body = [line]
            which = m[1] or m[2] or m[3]
            if which not in seen and which not in OWN:                          # a call can be there once for each platform
                seen.add(which)
                sort = "calls" if m[1] else "consts" if m[3] else "enums" if line.startswith("enum") else "records"
                # A constant may say it behind itself, or share the comment of the one above it.
                said = bool(above) or " # " in line or (sort == "consts" and bool(parts) and parts[-1][1] == "consts")
                parts.append((which, sort, said, "\n".join(above + body)))
            above, n = [], end
        else:
            above = []
        n += 1
    return top, parts


def prose(top):
    """The comment of a module as Markdown: its paragraphs, and what is set in as code, in Cyrius or as rules."""
    out, code = [], []
    for i, line in enumerate(top + [""]):
        if line.startswith("    "):
            code.append(line[4:])
        elif code and not line.strip() and i + 1 < len(top) and top[i + 1].startswith("    "):
            code.append("")
        elif code:
            out += ["```cyrius" if any(";" in c for c in code) else "```cyml", *code, "```", ""] + [line] * bool(line.strip())
            code = []
        else:
            out.append(line)
    text = "\n".join(out).strip()
    return text[:1].upper() + text[1:]


def page():
    """The whole page, and the names of what has no comment."""
    count, rows, text, bare = dict.fromkeys(("calls", "records", "enums", "consts"), 0), [], [], []
    for name in modules():
        top, parts = module(name)
        if not parts:
            continue
        for which, sort, said, _ in parts:
            count[sort] += 1
            if not said:
                bare.append(f"{which} in src/{name}.cyr")
        about = re.match(r".*?[.:](?=\s|$)", " ".join(top[:4]) + " ")
        about = about[0].rstrip(".:") if about else top[0]
        calls = ", ".join(f"`{p[0]}`" for p in parts if p[1] == "calls")
        rows.append(f"| [{name}](#{name}) | {about[:1].upper() + about[1:]} | {calls} |")
        text.append(f"## {name}\n\n{prose(top)}\n\n```cyrius\n" + "\n\n".join(p[3] for p in parts) + "\n```\n")
    return HEAD.format(**count) + "\n".join(rows) + "\n\n" + "\n".join(text), bare


def main():
    new, bare = page()
    for b in bare:
        print(f"without a comment: {b}")
    if sys.argv[1:] == ["--check"]:
        old = open(PAGE, encoding="utf-8").read() if os.path.exists(PAGE) else ""
        if new != old:
            print(f"{PAGE} is not current: python3 scripts/reference.py")
        known, lost = set(re.findall(r"\w+", new)) | {"HADA_NO_COMMANDS"}, []
        for path in ["README.md", *sorted(glob.glob("docs/guides/*.md"))]:
            for name in sorted(set(re.findall(r"\b(?:hada_[a-z]\w*|HADA_[A-Z]\w*|Hada[A-Z]\w*)", open(path, encoding="utf-8").read())) - known):
                lost.append(name)
                print(f"{path}: there is no {name}")
        sys.exit(new != old or bool(bare or lost))
    if sys.argv[1:]:
        sys.exit(__doc__)
    with open(PAGE, "w", encoding="utf-8") as f:
        f.write(new)
    print(f"{len(new.splitlines())} lines")


if __name__ == "__main__":
    main()
