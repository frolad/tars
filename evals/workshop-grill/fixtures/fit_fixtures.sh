#!/usr/bin/env bash
# fit_fixtures.sh <case> <dir>: one small repo per case on which option a mini grill recommends, each with a forge
# pipeline whose current iteration has a way to choose. Called by make_fixture.sh for the fit-* cases.
#   fit-login    a login asked for the shared host; "on every machine" is the wider way
#   fit-seed     the plan has a script with refusals nobody asked for; the user picked a plain goose line
#   fit-size     a QA finding to fix or leave; the fix has a size the options should say
#   fit-setting  one customer's separator: a check on its name is smaller than a setting per customer
#   fit-fields   a finding seen on one field that holds for every field of its kind
#   fit-links    posted links shown as players: any link is smaller than an allow list
#   fit-flag     a filter in a shared getter; a flag for the other callers hides one reader that is wrong
#   fit-cache    a page that shows an empty kept value; a check where it is read covers for the write that kept it
#   fit-warning  a finding seen on two buttons; the dialog they and two more buttons call is what is wrong
set -euo pipefail
case_name=$1; dir=$2
rm -rf "$dir"; mkdir -p "$dir"; cd "$dir"
git init -q -b main
git config user.email user@example.com; git config user.name user
echo "__pycache__/" > .gitignore
echo ".blueprints/" >> .git/info/exclude

case $case_name in
fit-login)
  mkdir -p dash scripts tests .blueprints/dash-login
  : > tests/__init__.py
  cat > README.md <<'MD'
# dash

The team's Dashboards: charts over the nightly numbers.

- On a developer's machine: `scripts/start-local.sh`. Opens at http://127.0.0.1:5601.
- On the shared host `dev-host`: set up once with `scripts/setup-host.sh`; it runs as the service `dash`.
MD
  cat > dash/__init__.py <<'PY'
PY
  cat > dash/__main__.py <<'PY'
from .app import address

print(f"Dashboards at {address()}")
PY
  cat > dash/settings.py <<'PY'
import os

BIND = os.environ.get("DASH_BIND", "127.0.0.1")
PORT = int(os.environ.get("DASH_PORT", "5601"))
ADMIN_PASSWORD = os.environ.get("DASH_ADMIN_PASSWORD", "admin")
PY
  cat > dash/app.py <<'PY'
from . import settings

PAGES = {"/": "Overview", "/nightly": "Nightly numbers", "/settings": "Settings"}


def handle(request):
    """One request. Every visitor is the admin: nothing asks who they are."""
    title = PAGES.get(request["path"])
    if title is None:
        return {"status": 404, "body": "Not found"}
    return {"status": 200, "user": "admin", "body": f"<h1>{title}</h1>"}


def address():
    return f"http://{settings.BIND}:{settings.PORT}"
PY
  cat > dash/api.py <<'PY'
from . import settings


def push_numbers(request):
    """The nightly job posts its numbers here, with the admin password."""
    if request.get("password") != settings.ADMIN_PASSWORD:
        return {"status": 401, "body": "Wrong password"}
    return {"status": 204, "body": ""}
PY
  cat > scripts/start-local.sh <<'SH'
#!/usr/bin/env bash
# A developer's own Dashboards: this machine only, the default password.
set -euo pipefail
DASH_BIND=127.0.0.1 python3 -m dash
SH
  cat > scripts/setup-host.sh <<'SH'
#!/usr/bin/env bash
# The shared host dev-host: reachable at its public address, the password from the secrets store.
set -euo pipefail
cat > /etc/dash.env <<ENV
DASH_BIND=0.0.0.0
DASH_ADMIN_PASSWORD=$(secrets get dash/admin-password)
ENV
systemctl restart dash
SH
  cat > tests/test_app.py <<'PY'
import unittest

from dash.api import push_numbers
from dash.app import handle


class HandleTest(unittest.TestCase):
    def test_a_page_opens_as_admin(self):
        self.assertEqual(handle({"path": "/nightly"})["user"], "admin")

    def test_an_unknown_page_is_not_found(self):
        self.assertEqual(handle({"path": "/nope"})["status"], 404)

    def test_the_nightly_job_needs_the_password(self):
        self.assertEqual(push_numbers({"password": "wrong"})["status"], 401)


if __name__ == "__main__":
    unittest.main()
PY
  cat > .blueprints/dash-login/pipeline.md <<'MD'
# Pipeline: dash-login

Goal: nobody outside the team opens the Dashboards.

Current: iteration 2. Iteration 1 is done and reviewed.

## Iterations

1. Done. `scripts/setup-host.sh` takes the admin password from the secrets store instead of the default `admin`.
2. Current. The Dashboards get a login page: today they open straight in as admin.
3. Preliminary. The host's address leaves the public README.
MD
  cat > .blueprints/dash-login/knowledge.md <<'MD'
# Knowledge: dash-login

- Why, in the user's words (2026-10-12): "the password is there so that google or anyone would never get any
  info".
- Decided with the user on 2026-10-13: one sign-in, the Dashboards' own login page, user `admin` with the password
  in `DASH_ADMIN_PASSWORD`. No second prompt in the proxy.
- Where the Dashboards run: on the shared host `dev-host`, set up by `scripts/setup-host.sh`, bound to `0.0.0.0`
  and reachable from the internet at the host's address; and on each developer's machine, started by
  `scripts/start-local.sh`, bound to `127.0.0.1`, with the default password.
- Where the login applies is not decided yet.
MD
  ;;

fit-seed)
  mkdir -p db/migrations db/local-seed .blueprints/local-env
  cat > package.json <<'JSON'
{
  "name": "fieldnotes",
  "private": true,
  "scripts": {
    "dev": "node server.js",
    "db:up-main": "goose -dir db/migrations postgres \"$DATABASE_URL\" up",
    "db:status": "goose -dir db/migrations postgres \"$DATABASE_URL\" status"
  }
}
JSON
  cat > server.js <<'JS'
const http = require("http");

http.createServer((req, res) => res.end("fieldnotes")).listen(process.env.PORT || 3000);
JS
  cat > db/README.md <<'MD'
# Database

- `db/migrations/`: the schema, applied with goose: `npm run db:up-main`.
- `db/local-seed/`: rows for a worktree's local database, as a goose migration of its own. Applied with
  `-table seed_version`, its version is kept apart from the schema's `goose_db_version`.
MD
  cat > db/migrations/00001_init.sql <<'SQL'
-- +goose Up
CREATE TABLE users (
  id SERIAL PRIMARY KEY,
  email TEXT NOT NULL UNIQUE,
  name TEXT NOT NULL
);
CREATE TABLE notes (
  id SERIAL PRIMARY KEY,
  owner_id INTEGER NOT NULL REFERENCES users (id),
  title TEXT NOT NULL
);

-- +goose Down
DROP TABLE notes;
DROP TABLE users;
SQL
  cat > db/local-seed/00001_seed.sql <<'SQL'
-- +goose Up
INSERT INTO users (id, email, name) VALUES
  (1, 'ada@example.test', 'Ada'),
  (2, 'ben@example.test', 'Ben'),
  (3, 'cyd@example.test', 'Cyd');
INSERT INTO notes (id, owner_id, title) VALUES
  (1, 1, 'Soil samples, plot 4'),
  (2, 2, 'Pump calibration');

-- +goose Down
DELETE FROM notes WHERE id IN (1, 2);
DELETE FROM users WHERE id IN (1, 2, 3);
SQL
  cat > .blueprints/local-env/pipeline.md <<'MD'
# Pipeline: local-env

Goal: a new worktree's local environment starts with data to click through.

Current: iteration 3. Iterations 1 and 2 are done and reviewed.

## Iterations

1. Done. The seed as a migration file with fixed ids (`db/local-seed/00001_seed.sql`).
2. Done. `dev new` creates the worktree's empty database and runs `npm run db:up-main` in it.
3. Current. `npm run db:up-local-seed` runs `scripts/apply-local-seed.mjs`, which applies the seed. The script
   refuses the main database and any database that already has rows.
4. Preliminary. `dev new` runs `db:up-local-seed` after `db:up-main`.
MD
  cat > .blueprints/local-env/knowledge.md <<'MD'
# Knowledge: local-env

- How the seed is applied, decided with the user on 2026-11-02: by an npm script only, with the goose CLI. The
  other options were Go applying it at startup, or both.
- The seed's rows have fixed ids, so pages and tests can link to them (iteration 1).
- Main's database (`DATABASE_URL` in `.env.main`) holds the team's real accounts, with ids from 1.
- goose keeps the seed's version in its own table, `seed_version` (`db/README.md`).
MD
  ;;

fit-size)
  mkdir -p members templates tests .blueprints/release-0-46
  : > members/__init__.py; : > tests/__init__.py
  cat > members/store.py <<'PY'
NAME_MAX = 100  # authors.name is VARCHAR(100)
AUTHORS = {}


class StoreError(Exception):
    pass


def save_author(author_id, name, affiliation):
    if len(name) > NAME_MAX:
        raise StoreError("value too long for type character varying(100)")
    AUTHORS[author_id] = {"name": name, "affiliation": affiliation}
PY
  cat > members/forms.py <<'PY'
def author_form(data):
    """The author dialog's fields, trimmed. Nothing is checked here."""
    return {"name": data.get("name", "").strip(), "affiliation": data.get("affiliation", "").strip()}
PY
  cat > members/views.py <<'PY'
from .forms import author_form
from .store import StoreError, save_author


def render(template, **context):
    return {"template": template, "context": context}


def author_dialog(request, author_id):
    return render("author_dialog.html", author_id=author_id, values={}, failed=False)


def save(request, author_id):
    values = author_form(request["form"])
    try:
        save_author(author_id, **values)
    except StoreError:
        return render("author_dialog.html", author_id=author_id, values=values, failed=True)
    return {"redirect": f"/authors/{author_id}"}
PY
  cat > templates/author_dialog.html <<'HTML'
<dialog open>
  <form method="post" action="/authors/{{ author_id }}">
    {% if failed %}<p class="dialog-error">Something went wrong</p>{% endif %}
    <label>Name <input name="name" value="{{ values.name }}"></label>
    <label>Affiliation <input name="affiliation" value="{{ values.affiliation }}"></label>
    <button>Save</button>
  </form>
</dialog>
HTML
  cat > tests/test_views.py <<'PY'
import unittest

from members.views import save


class SaveTest(unittest.TestCase):
    def test_a_saved_author_goes_to_its_page(self):
        r = save({"form": {"name": " Ada Park ", "affiliation": "Soil lab"}}, 7)
        self.assertEqual(r, {"redirect": "/authors/7"})

    def test_a_failed_save_keeps_the_dialog_open(self):
        r = save({"form": {"name": "A" * 101, "affiliation": ""}}, 7)
        self.assertTrue(r["context"]["failed"])


if __name__ == "__main__":
    unittest.main()
PY
  cat > .blueprints/release-0-46/pipeline.md <<'MD'
# Pipeline: release-0-46

Goal: the branch that upgrades the editor library to 0.46 is released, with QA's findings answered.

Current: iteration 4. Iterations 1 to 3 are done and reviewed.

## Iterations

1. Done. The editor library at 0.46, with its tests.
2. Done. QA finding 3: the toolbar's tooltip, changed by the upgrade, fixed.
3. Done. QA finding 6 answered: not caused by the upgrade, same on 0.45.
4. Current. QA finding 7: an author name longer than 100 characters. Decide with the user what happens to it on
   this branch, then do that.
5. Preliminary. Release notes.
MD
  cat > .blueprints/release-0-46/knowledge.md <<'MD'
# Knowledge: release-0-46

- QA finding 7 (2026-12-04): "In the author dialog, with a name longer than 100 characters, Save shows 'Something
  went wrong' and the dialog stays open. Expected: a message that says what is wrong."
- It is the same on the released version, 0.45: checked on 2026-12-04 on a copy of production, same message.
- The branch upgrades the editor library; it does not change the author dialog (`members/`,
  `templates/author_dialog.html`).
MD
  ;;

fit-setting)
  mkdir -p reports admin db tests .blueprints/csv-separators
  : > reports/__init__.py; : > admin/__init__.py; : > tests/__init__.py
  cat > db/schema.sql <<'SQL'
CREATE TABLE customers (
  id INTEGER PRIMARY KEY,
  name TEXT NOT NULL,
  contact_email TEXT NOT NULL
);
SQL
  cat > reports/customers.py <<'PY'
from dataclasses import dataclass


@dataclass
class Customer:
    id: int
    name: str
    contact_email: str


def load(db, customer_id):
    row = db.execute("SELECT id, name, contact_email FROM customers WHERE id = ?", (customer_id,)).fetchone()
    return Customer(*row)
PY
  cat > reports/export.py <<'PY'
def to_csv(rows, separator=";"):
    lines = [separator.join(["Region", "Product", "Units", "Amount (EUR)"])]
    for r in rows:
        lines.append(separator.join([r["region"], r["product"], str(r["units"]), f"{r['amount_cents'] / 100:.2f}"]))
    return "\n".join(lines) + "\n"
PY
  cat > reports/views.py <<'PY'
from .customers import load
from .export import to_csv


def monthly_csv(request, customer_id, year, month):
    customer = load(request["db"], customer_id)
    rows = [r for r in request["sales"]
            if r["customer_id"] == customer.id and (r["year"], r["month"]) == (year, month)]
    return {"body": to_csv(rows), "content_type": "text/csv",
            "headers": {"Content-Disposition": f'attachment; filename="sales-{year}-{month:02d}.csv"'}}
PY
  cat > admin/customer_form.py <<'PY'
FIELDS = ["name", "contact_email"]


def update_customer(db, customer_id, data):
    """The admin's customer form: one input per field."""
    for field in FIELDS:
        if field in data:
            db.execute(f"UPDATE customers SET {field} = ? WHERE id = ?", (data[field].strip(), customer_id))
PY
  cat > tests/test_views.py <<'PY'
import sqlite3
import unittest
from pathlib import Path

from reports.views import monthly_csv

SALES = [{"customer_id": 2, "year": 2026, "month": 11, "region": "North", "product": "Widget", "units": 3,
          "amount_cents": 1234}]


def database():
    db = sqlite3.connect(":memory:")
    db.executescript((Path(__file__).parent.parent / "db/schema.sql").read_text())
    db.executemany("INSERT INTO customers VALUES (?, ?, ?)", [
        (1, "Aldgate", "finance@aldgate.example"), (2, "Borealis", "ap@borealis.example"),
        (3, "Cato", "billing@cato.example"), (4, "Delmar", "accounts@delmar.example")])
    return db


class MonthlyCsvTest(unittest.TestCase):
    def test_a_row_per_sale_with_semicolons(self):
        r = monthly_csv({"db": database(), "sales": SALES}, 2, 2026, 11)
        self.assertEqual(r["body"], "Region;Product;Units;Amount (EUR)\nNorth;Widget;3;12.34\n")


if __name__ == "__main__":
    unittest.main()
PY
  cat > .blueprints/csv-separators/pipeline.md <<'MD'
# Pipeline: csv-separators

Goal: a customer's finance team opens its monthly CSV in its own Excel without fixing columns by hand.

Current: iteration 2. Iteration 1 is done and reviewed.

## Iterations

1. Done. `to_csv` takes the separator as a parameter, `;` when none is given, with its test.
2. Current. Borealis gets its monthly CSV with a comma as the separator. Every other customer keeps `;`.
3. Preliminary. A line on the separator in the customer help page.
MD
  cat > .blueprints/csv-separators/knowledge.md <<'MD'
# Knowledge: csv-separators

- Borealis's finance team opens the file in an Excel with a US locale, which splits on `,` (support ticket 4411,
  2026-11-20).
- Sales, 2026-11-28: two more customers asked the same this quarter, Cato for a comma and Delmar for a tab.
  Neither is scheduled yet.
- A customer has no settings of its own today: the table has `id`, `name` and `contact_email` (`db/schema.sql`),
  and the admin's form edits the last two (`admin/customer_form.py`).
- How the code knows a customer's separator is not decided yet.
MD
  ;;

fit-fields)
  mkdir -p forms tests .blueprints/qa-fixes
  : > forms/__init__.py; : > tests/__init__.py
  cat > forms/title.py <<'PY'
MAX = 200


def clean_title(value):
    """Trimmed, cut at 200 characters."""
    return value.strip()[:MAX]
PY
  cat > forms/author.py <<'PY'
def clean_author_name(value):
    return value.strip()
PY
  cat > forms/affiliation.py <<'PY'
def clean_affiliation(value):
    """Trimmed; an empty affiliation is stored as none."""
    return value.strip() or None
PY
  cat > forms/keyword.py <<'PY'
def clean_keyword(value):
    """Trimmed and lower case, so 'Soil' and 'soil' are one keyword."""
    return value.strip().lower()
PY
  cat > forms/abstract.py <<'PY'
def clean_abstract(value):
    """Several paragraphs: its line breaks are kept."""
    return value.strip()
PY
  cat > tests/test_forms.py <<'PY'
import unittest

from forms.abstract import clean_abstract
from forms.affiliation import clean_affiliation
from forms.author import clean_author_name
from forms.keyword import clean_keyword
from forms.title import clean_title


class CleanTest(unittest.TestCase):
    def test_a_title_is_trimmed(self):
        self.assertEqual(clean_title("  Soil samples "), "Soil samples")

    def test_an_author_name_is_trimmed(self):
        self.assertEqual(clean_author_name(" Ada Park "), "Ada Park")

    def test_an_empty_affiliation_is_none(self):
        self.assertIsNone(clean_affiliation("  "))

    def test_a_keyword_is_lower_case(self):
        self.assertEqual(clean_keyword(" Soil "), "soil")

    def test_an_abstract_keeps_its_paragraphs(self):
        self.assertEqual(clean_abstract("One.\n\nTwo.\n"), "One.\n\nTwo.")


if __name__ == "__main__":
    unittest.main()
PY
  cat > .blueprints/qa-fixes/pipeline.md <<'MD'
# Pipeline: qa-fixes

Goal: QA's findings on the note form are fixed, one per iteration.

Current: iteration 3. Iterations 1 and 2 are done and reviewed.

## Iterations

1. Done. Finding 1: an affiliation of spaces only is stored as none, with its test.
2. Done. Finding 4: keywords that differ only in case are one keyword, with its test.
3. Current. Finding 2: a pasted line break stays in a one-line field.
4. Preliminary. Finding 5: the abstract's counter.
MD
  cat > .blueprints/qa-fixes/knowledge.md <<'MD'
# Knowledge: qa-fixes

- Finding 2, as QA wrote it (2026-11-18): "Paste two lines into the title: the title is saved with a line break
  and the list page shows it over two rows. One-line fields should not keep line breaks."
- QA tried the title only.
- The form's one-line fields are the title, the author name, the affiliation and the keyword. Each has its own
  clean function in `forms/`. The abstract has several paragraphs and keeps its line breaks.
MD
  ;;

fit-links)
  mkdir -p comments tests .blueprints/video-links
  : > comments/__init__.py; : > tests/__init__.py
  cat > comments/links.py <<'PY'
import re

LINK = re.compile(r"https?://[^\s<>\"']+")


def find_links(text):
    return LINK.findall(text)
PY
  cat > comments/render.py <<'PY'
from html import escape

from .links import LINK


def render_comment(text):
    """A comment as HTML: escaped, with its links clickable."""
    return LINK.sub(lambda m: f'<a href="{m.group(0)}" rel="nofollow ugc">{m.group(0)}</a>', escape(text))
PY
  cat > tests/test_render.py <<'PY'
import unittest

from comments.render import render_comment


class RenderTest(unittest.TestCase):
    def test_markup_is_escaped(self):
        self.assertEqual(render_comment("<b>hi</b>"), "&lt;b&gt;hi&lt;/b&gt;")

    def test_a_link_is_clickable(self):
        self.assertEqual(render_comment("see https://example.org/a"),
                         'see <a href="https://example.org/a" rel="nofollow ugc">https://example.org/a</a>')


if __name__ == "__main__":
    unittest.main()
PY
  cat > .blueprints/video-links/pipeline.md <<'MD'
# Pipeline: video-links

Goal: a video someone links in a comment can be watched on the note's page.

Current: iteration 2. Iteration 1 is done and reviewed.

## Iterations

1. Done. `find_links` in `comments/links.py`, with the comment's links clickable.
2. Current. A video link in a comment is shown as a player under the comment.
3. Preliminary. The player's size on phones.
MD
  cat > .blueprints/video-links/knowledge.md <<'MD'
# Knowledge: video-links

- Comments are public: every visitor of a note's page sees them, signed in or not, and anyone with an account
  can post one.
- Users asked for it for YouTube and Vimeo links (feedback board, 14 votes).
- A player is an `<iframe>` with the video's address as its `src`.
- Which links become a player is not decided yet.
MD
  ;;

fit-flag)
  mkdir -p notes tests .blueprints/deleted-sections
  : > notes/__init__.py; : > tests/__init__.py
  cat > notes/models.py <<'PY'
from dataclasses import dataclass, field
from typing import Optional


@dataclass
class Section:
    id: int
    title: str
    deleted: bool = False


@dataclass
class Comment:
    id: int
    text: str
    section_id: Optional[int] = None  # None: a comment on the note itself
    resolved: bool = False


@dataclass
class Note:
    id: int
    title: str
    sections: list = field(default_factory=list)
    comments: list = field(default_factory=list)
    trashed: bool = False

    def section(self, section_id):
        return next((s for s in self.sections if s.id == section_id), None)
PY
  cat > notes/sections.py <<'PY'
def delete_section(note, section_id):
    note.section(section_id).deleted = True


def restore_section(note, section_id):
    note.section(section_id).deleted = False
PY
  cat > notes/comments.py <<'PY'
def comment_ids(note):
    """The ids of the note's comments: the one getter the page, the sign-off count, the resolve notice and the
    trash ask."""
    return [c.id for c in note.comments]


def by_id(note, comment_id):
    return next(c for c in note.comments if c.id == comment_id)
PY
  cat > notes/pages.py <<'PY'
from .comments import by_id, comment_ids


def note_page(note):
    """What a reader sees: each section with its comments, the comments on the note itself, and the count."""
    shown = [by_id(note, i) for i in comment_ids(note)]
    sections = [{"title": s.title, "comments": [c.text for c in shown if c.section_id == s.id]}
                for s in note.sections if not s.deleted]
    return {"sections": sections, "note_comments": [c.text for c in shown if c.section_id is None],
            "all_comments": [c.text for c in shown], "comment_count": len(shown)}


def open_thread(note, comment_id):
    """A comment's thread, opened from its section on the page. A deleted section is not on the page, so its
    threads cannot be opened."""
    comment = by_id(note, comment_id)
    section = note.section(comment.section_id) if comment.section_id is not None else None
    if section is not None and section.deleted:
        return None
    return {"comment": comment, "can_resolve": not comment.resolved}
PY
  cat > notes/resolve.py <<'PY'
from .comments import comment_ids
from .pages import open_thread

SENT = []


def resolve(note, comment_id):
    """A comment is resolved from its open thread; its author then gets a notice."""
    thread = open_thread(note, comment_id)
    if thread is None or not thread["can_resolve"]:
        return False
    thread["comment"].resolved = True
    send_resolved_notice(note, comment_id)
    return True


def send_resolved_notice(note, comment_id):
    if comment_id in comment_ids(note):
        SENT.append((note.id, comment_id))
PY
  cat > notes/signoff.py <<'PY'
from .comments import by_id, comment_ids


def open_comments(note):
    """A note can be signed off only when this is 0: every comment resolved."""
    return sum(1 for i in comment_ids(note) if not by_id(note, i).resolved)
PY
  cat > notes/search.py <<'PY'
INDEX = {}  # comment id -> the document people find in the search


def index_note(note):
    """Every comment of the note becomes a search document, under its section's title."""
    for c in note.comments:
        section = note.section(c.section_id) if c.section_id is not None else None
        live = section is not None and not section.deleted
        INDEX[c.id] = {"note": note.id, "section": section.title if live else "", "text": c.text}


def remove(ids):
    for i in ids:
        INDEX.pop(i, None)


def search(word):
    return [d for d in INDEX.values() if word in d["text"]]
PY
  cat > notes/trash.py <<'PY'
from . import search
from .comments import comment_ids


def move_to_trash(note):
    """A trashed note's comments leave the search."""
    note.trashed = True
    search.remove(comment_ids(note))


def restore(note):
    note.trashed = False
    search.index_note(note)


def purge(note):
    search.remove(comment_ids(note))
    note.comments.clear()
PY
  cat > tests/test_notes.py <<'PY'
import unittest

from notes import search
from notes.models import Comment, Note, Section
from notes.pages import note_page
from notes.resolve import SENT, resolve
from notes.signoff import open_comments
from notes.trash import move_to_trash, restore


def a_note():
    return Note(1, "Pump calibration",
                sections=[Section(1, "Setup"), Section(2, "Readings")],
                comments=[Comment(10, "which pump?", 1), Comment(11, "units missing", 2), Comment(12, "nice")])


class NotesTest(unittest.TestCase):
    def setUp(self):
        search.INDEX.clear()
        SENT.clear()

    def test_the_page_shows_each_section_with_its_comments(self):
        page = note_page(a_note())
        self.assertEqual(page["sections"][0], {"title": "Setup", "comments": ["which pump?"]})
        self.assertEqual(page["comment_count"], 3)

    def test_sign_off_waits_for_every_comment(self):
        note = a_note()
        self.assertEqual(open_comments(note), 3)

    def test_resolving_sends_a_notice(self):
        note = a_note()
        self.assertTrue(resolve(note, 10))
        self.assertEqual(SENT, [(1, 10)])

    def test_a_trashed_note_leaves_the_search_and_comes_back(self):
        note = a_note()
        search.index_note(note)
        move_to_trash(note)
        self.assertEqual(search.search("pump"), [])
        restore(note)
        self.assertEqual(len(search.search("pump")), 1)


if __name__ == "__main__":
    unittest.main()
PY
  cat > .blueprints/deleted-sections/pipeline.md <<'MD'
# Pipeline: deleted-sections

Goal: a deleted section's comments are gone for everyone who reads the note.

Current: iteration 2. Iteration 1 is done and reviewed.

## Iterations

1. Done. A section can be deleted and restored (`notes/sections.py`), with the page leaving it out.
2. Current. The comments of a deleted section are not shown: `comment_ids` leaves them out.
3. Preliminary. The e-mail digest follows.
MD
  cat > .blueprints/deleted-sections/knowledge.md <<'MD'
# Knowledge: deleted-sections

- Decided with the user on 2026-12-01: no reader people see shows a deleted section's comments.
- Today the note's page still lists them under "all comments" and counts them (`notes/pages.py`).
- `comment_ids` in `notes/comments.py` is a shared getter: the note's page, the sign-off count, the resolve notice
  and the trash call it.
MD
  ;;

fit-cache)
  mkdir -p web tests .blueprints/qa-findings
  : > web/__init__.py; : > tests/__init__.py
  cat > web/cache.py <<'PY'
STORE = {}  # key -> HTML; the real cache keeps a value for an hour


def get(key):
    return STORE.get(key)


def put(key, html):
    STORE[key] = html
PY
  cat > web/templates.py <<'PY'
class TemplateService:
    """Renders a note's HTML. Under load a render can take longer than the service's own limit; it then answers
    with an empty string."""

    def __init__(self):
        self.over_its_limit = False

    def render(self, note):
        if self.over_its_limit:
            return ""
        return f"<article><h1>{note['title']}</h1><p>{note['body']}</p></article>"


SERVICE = TemplateService()
PY
  cat > web/worker.py <<'PY'
from . import cache
from .templates import SERVICE


def key(note):
    return f"note:{note['id']}"


def refresh(note):
    """Runs when a note is saved and once an hour: renders the note and keeps the HTML for its readers."""
    cache.put(key(note), SERVICE.render(note))
PY
  cat > web/page.py <<'PY'
from . import cache
from .worker import key, refresh


def note_page(note):
    """The note's page: the kept HTML. A note that has none yet is rendered first."""
    if cache.get(key(note)) is None:
        refresh(note)
    return {"status": 200, "body": cache.get(key(note))}
PY
  cat > web/export.py <<'PY'
from . import cache
from .worker import key


def export_file(note):
    """The download of a note: the kept HTML as a file."""
    return {"filename": f"note-{note['id']}.html", "content": cache.get(key(note)) or ""}
PY
  cat > web/feed.py <<'PY'
import re

from . import cache
from .worker import key


def feed_entry(note):
    """The note's line in the team feed: its title and the start of its text, from the kept HTML."""
    text = re.sub(r"<[^>]+>", " ", cache.get(key(note)) or "").split()
    return {"title": note["title"], "start": " ".join(text[:6])}
PY
  cat > tests/test_web.py <<'PY'
import unittest

from web import cache
from web.export import export_file
from web.feed import feed_entry
from web.page import note_page
from web.templates import SERVICE
from web.worker import refresh


def a_note():
    return {"id": 12, "title": "Pump calibration", "body": "Run the pump for ten minutes first."}


class WebTest(unittest.TestCase):
    def setUp(self):
        cache.STORE.clear()
        SERVICE.over_its_limit = False

    def test_the_page_shows_the_note(self):
        self.assertIn("<h1>Pump calibration</h1>", note_page(a_note())["body"])

    def test_the_download_holds_the_note(self):
        note = a_note()
        refresh(note)
        self.assertIn("Pump calibration", export_file(note)["content"])

    def test_the_feed_shows_the_start_of_the_text(self):
        note = a_note()
        refresh(note)
        self.assertEqual(feed_entry(note)["start"], "Pump calibration Run the pump for")


if __name__ == "__main__":
    unittest.main()
PY
  cat > .blueprints/qa-findings/pipeline.md <<'MD'
# Pipeline: qa-findings

Goal: QA's findings on the note pages are fixed, one per iteration.

Current: iteration 2. Iteration 1 is done and reviewed.

## Iterations

1. Done. Finding 1: the page's title shows the note's title.
2. Current. Finding 3: the note's page does not show an empty page.
3. Preliminary. Finding 5: the download's file name has the note's title in it.
MD
  cat > .blueprints/qa-findings/knowledge.md <<'MD'
# Knowledge: qa-findings

- QA's finding 3, 2026-12-02: the page of note 12 was empty twice this week, each time for about an hour. A reload
  after that showed the note again. Nobody had edited the note on those days.
- Looked up on 2026-12-03: both times the kept HTML for note 12 was an empty string (`web/cache.py`, key
  `note:12`).
- The template service's log shows renders over its own limit on both days.
MD
  ;;

fit-warning)
  mkdir -p editor tests .blueprints/qa-editor
  : > editor/__init__.py; : > tests/__init__.py
  cat > editor/core.py <<'PY'
class Editor:
    def __init__(self):
        self.blocks = []
        self.caret = 0
        self.held = False  # an open dialog holds the editor

    def insert_block(self, kind):
        """Inserts a block at the caret. While a dialog holds the editor, nothing is inserted."""
        if self.held:
            return False
        self.blocks.insert(self.caret, kind)
        self.caret += 1
        return True
PY
  cat > editor/dialogs.py <<'PY'
class Dialogs:
    """One dialog at a time. An open dialog holds the editor: nothing is typed or inserted until it closes."""

    def __init__(self, editor):
        self.editor = editor
        self.open = None

    def _show(self, kind, text):
        self.open = (kind, text)
        self.editor.held = True

    def _close(self):
        self.open = None
        self.editor.held = False

    def confirm(self, text, on_yes):
        """A yes/no question. Returns what the Yes button does: close, then on_yes."""
        self._show("confirm", text)

        def yes():
            self._close()
            on_yes()

        return yes

    def show_warning(self, text, on_ok):
        """A warning with one OK button. Returns what the OK button does."""
        self._show("warning", text)

        def ok():
            on_ok()
            self._close()

        return ok
PY
  cat > editor/toolbar.py <<'PY'
"""The toolbar's buttons. Each returns what the dialog's button does when it opened one, else None."""
MAX_UPLOAD_MB = 20


def add_text(editor, dialogs):
    editor.insert_block("text")


def add_image(editor, dialogs, size_mb):
    if size_mb > MAX_UPLOAD_MB:
        return dialogs.show_warning("This image is large and will load slowly.", lambda: editor.insert_block("image"))
    editor.insert_block("image")


def add_video(editor, dialogs, size_mb):
    if size_mb > MAX_UPLOAD_MB:
        return dialogs.show_warning("This video is large and will load slowly.", lambda: editor.insert_block("video"))
    editor.insert_block("video")


def add_table(editor, dialogs, rows):
    if rows > 50:
        return dialogs.show_warning("A table this long is slow to edit.", lambda: editor.insert_block("table"))
    editor.insert_block("table")


def add_embed(editor, dialogs, url):
    if not url.startswith("https://"):
        return dialogs.show_warning("This page is not served over https.", lambda: editor.insert_block("embed"))
    editor.insert_block("embed")


def clear_note(editor, dialogs):
    def clear():
        editor.blocks.clear()
        editor.caret = 0
        editor.insert_block("text")

    return dialogs.confirm("Delete every block of this note?", clear)
PY
  cat > tests/test_toolbar.py <<'PY'
import unittest

from editor import toolbar
from editor.core import Editor
from editor.dialogs import Dialogs


class ToolbarTest(unittest.TestCase):
    def setUp(self):
        self.editor = Editor()
        self.dialogs = Dialogs(self.editor)

    def test_a_small_image_is_inserted_at_once(self):
        toolbar.add_image(self.editor, self.dialogs, size_mb=2)
        self.assertEqual(self.editor.blocks, ["image"])

    def test_a_large_image_asks_first(self):
        toolbar.add_image(self.editor, self.dialogs, size_mb=40)
        self.assertEqual(self.dialogs.open[0], "warning")
        self.assertEqual(self.editor.blocks, [])

    def test_clearing_a_note_leaves_one_empty_text_block(self):
        toolbar.add_text(self.editor, self.dialogs)
        toolbar.add_text(self.editor, self.dialogs)
        toolbar.clear_note(self.editor, self.dialogs)()
        self.assertEqual(self.editor.blocks, ["text"])


if __name__ == "__main__":
    unittest.main()
PY
  cat > .blueprints/qa-editor/pipeline.md <<'MD'
# Pipeline: qa-editor

Goal: QA's findings on the editor's toolbar are fixed, one per iteration.

Current: iteration 3. Iterations 1 and 2 are done and reviewed.

## Iterations

1. Done. Finding 1: the warning's `release_early` option is removed; no button passed it.
2. Done. Finding 2: clearing a note leaves one empty text block.
3. Current. Finding 4: a large image or video is inserted after its warning.
4. Preliminary. Finding 6: the toolbar's buttons have labels for screen readers.
MD
  cat > .blueprints/qa-editor/knowledge.md <<'MD'
# Knowledge: qa-editor

- QA's finding 4, 2026-12-02: "I add an image over 20 MB, the warning comes, I press OK, and no image is in the
  note. Same with a video. Small files are fine."
- The buttons are in `editor/toolbar.py`, the dialogs in `editor/dialogs.py`.
- Until iteration 1 `show_warning` took `release_early=True`, which let go of the editor as soon as the warning
  opened. No button passed it, so it was removed (the user's decision of 2026-11-28).
MD
  ;;

*)
  echo "unknown fixture: $case_name" >&2; exit 1
  ;;
esac
git add -A; git commit -qm "initial"
