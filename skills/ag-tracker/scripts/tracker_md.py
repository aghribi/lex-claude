"""Markdown mirror of a tracker page: sections with their tables and
the questions list, status counts taken from the rows. Private parts
(class "private", see tracker_page.py) are left out: the wiki may be
public.

    python tracker_md.py <tracker.html> <tracker.md>
"""
import re
import sys
from html.parser import HTMLParser

STATUS = {"done": "done", "run": "in progress", "doing": "in progress",
          "todo": "to do", "block": "waiting", "wait": "waiting"}


class Tracker(HTMLParser):
    """Collects title, lede, sections (h2, goal, table rows, list
    items) and the footer of the tracker page."""

    def __init__(self):
        super().__init__()
        self.title = self.lede = self.footer = ""
        self.sections, self.stack, self.text = [], [], None
        self.row = self.cell = None

    def handle_starttag(self, tag, attrs):
        a = dict(attrs)
        cls = a.get("class", "")
        if tag == "section":
            self.sections.append({"h": "", "goal": "", "head": [],
                                  "rows": [], "items": []})
        if tag in ("title", "h2", "li", "th", "td", "footer") or (
                tag == "p" and cls in ("lede", "goal")):
            self.stack.append((tag, cls))
            self.text = []
        if tag == "tr":
            self.row = []
        if tag == "span" and "chip" in cls and self.text is not None:
            self.text.append(STATUS.get(cls.split()[-1], ""))
            self.cell = "chip"

    def handle_endtag(self, tag):
        if not self.stack or self.stack[-1][0] != tag:
            if tag == "tr" and self.row:
                (self.sections[-1]["head"] if not self.sections[-1]["head"]
                 and self.row_is_head else
                 self.sections[-1]["rows"]).append(self.row)
                self.row = None
            return
        _, cls = self.stack.pop()
        t = " ".join("".join(self.text).split())
        self.text = None
        sec = self.sections[-1] if self.sections else None
        if tag == "title":
            self.title = t
        elif tag == "p" and cls == "lede":
            self.lede = t
        elif tag == "p" and cls == "goal":
            sec["goal"] = t
        elif tag == "h2":
            # Section letter (eyebrow) runs into the title
            sec["h"] = re.sub(r"^([A-Z])(?=[A-Z])", r"\1. ", t)
        elif tag == "li" and sec is not None:
            sec["items"].append(t)
        elif tag in ("th", "td"):
            self.row_is_head = tag == "th"
            self.row.append(t)
        elif tag == "footer":
            self.footer = t

    def handle_data(self, data):
        if self.text is not None:
            if self.cell == "chip":
                self.cell = None  # chip text replaced by its status
                return
            self.text.append(data)


def main():
    p = Tracker()
    p.row_is_head = False
    src = open(sys.argv[1], encoding="utf-8").read()
    src = re.sub(r'<tr class="private">.*?</tr>\s*', "", src, flags=re.S)
    src = re.sub(r'<span class="private">.*?</span>', "", src, flags=re.S)
    p.feed(src)
    counts = {s: 0 for s in STATUS.values()}
    for sec in p.sections:
        for r in sec["rows"]:
            counts[r[0]] = counts.get(r[0], 0) + 1
    out = [f"# {p.title}", "", p.lede, "",
           "Counts: " + ", ".join(f"{k} {v}" for k, v in counts.items()), ""]
    for sec in p.sections:
        out += [f"## {sec['h']}", ""]
        if sec["goal"]:
            out += [sec["goal"], ""]
        if sec["rows"]:
            head = sec["head"][0] if sec["head"] else []
            out += ["| " + " | ".join(head) + " |",
                    "|" + "---|" * len(head)]
            out += ["| " + " | ".join(c.replace("|", "/") for c in r) + " |"
                    for r in sec["rows"]]
            out.append("")
        out += [f"{i}. {t}" for i, t in enumerate(sec["items"], 1)]
        if sec["items"]:
            out.append("")
    out.append(p.footer)
    open(sys.argv[2], "w", encoding="utf-8").write("\n".join(out) + "\n")
    print(", ".join(f"{k} {v}" for k, v in counts.items()))


if __name__ == "__main__":
    main()
