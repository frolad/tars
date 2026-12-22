#!/usr/bin/env bash
# make_fixture.sh <case> <dir>: a small git repo in the state the user left it.
set -euo pipefail
case_name=$1; dir=$2
rm -rf "$dir"; mkdir -p "$dir"; cd "$dir"
git init -q -b main
git config user.email user@example.com; git config user.name user
mkdir -p tests; : > tests/__init__.py
case $case_name in
stage-for-commit)
  echo "# pages" > README.md
  mkdir app; : > app/__init__.py
  cat > app/pages.py <<'PY'
def paginate(items, page, per_page=10):
    """Return the items on a 1-based page."""
    start = page * per_page
    return items[start:start + per_page]


def page_count(total, per_page=10):
    return (total + per_page - 1) // per_page
PY
  cat > tests/test_pages.py <<'PY'
import unittest

from app.pages import page_count, paginate


class PageCountTest(unittest.TestCase):
    def test_rounds_up(self):
        self.assertEqual(page_count(25), 3)

    def test_empty(self):
        self.assertEqual(page_count(0), 0)


class PaginateTest(unittest.TestCase):
    def test_empty_list(self):
        self.assertEqual(paginate([], 1), [])


if __name__ == "__main__":
    unittest.main()
PY
  ;;
new-write-path)
  echo "# notes" > README.md
  mkdir notes; : > notes/__init__.py
  cat > notes/store.py <<'PY'
import json
from pathlib import Path

MAX_TITLE = 100


class NotFound(Exception):
    pass


class Forbidden(Exception):
    pass


def check_title(title):
    title = (title or "").strip()
    if not title:
        raise ValueError("title is empty")
    if len(title) > MAX_TITLE:
        raise ValueError(f"title is longer than {MAX_TITLE} characters")
    return title


class NoteStore:
    """Notes kept in one JSON file: {"next_id": int, "notes": {id: note}}."""

    def __init__(self, path):
        self.path = Path(path)

    def _load(self):
        if not self.path.exists():
            return {"next_id": 1, "notes": {}}
        return json.loads(self.path.read_text())

    def _save(self, data):
        self.path.write_text(json.dumps(data))

    def create_note(self, user, title, body=""):
        data = self._load()
        note_id = data["next_id"]
        data["notes"][str(note_id)] = {"id": note_id, "owner": user, "title": check_title(title), "body": body}
        data["next_id"] = note_id + 1
        self._save(data)
        return note_id

    def get_note(self, user, note_id):
        note = self._load()["notes"].get(str(note_id))
        if note is None:
            raise NotFound(note_id)
        if note["owner"] != user:
            raise Forbidden(note_id)
        return note
PY
  cat > tests/test_store.py <<'PY'
import tempfile
import unittest
from pathlib import Path

from notes.store import NotFound, NoteStore


class NoteStoreTest(unittest.TestCase):
    def setUp(self):
        self.dir = tempfile.TemporaryDirectory()
        self.store = NoteStore(Path(self.dir.name) / "notes.json")

    def tearDown(self):
        self.dir.cleanup()

    def test_create_and_get(self):
        note_id = self.store.create_note("ann", "Groceries", "milk")
        self.assertEqual(self.store.get_note("ann", note_id)["title"], "Groceries")

    def test_get_missing(self):
        with self.assertRaises(NotFound):
            self.store.get_note("ann", 42)


if __name__ == "__main__":
    unittest.main()
PY
  ;;
prove-test-catches-bug)
  echo "# shop" > README.md
  mkdir shop; : > shop/__init__.py
  cat > shop/cart.py <<'PY'
def subtotal(items):
    """items: list of (price_cents, qty)."""
    return sum(price * qty for price, qty in items)


def total(items, discounts=()):
    """Cart total in cents after cart-wide discounts, never below zero."""
    amount = subtotal(items)
    off = 0
    for discount in discounts:
        off += discount
        amount -= discount
    return max(amount - off, 0)
PY
  cat > shop/shipping.py <<'PY'
FREE_FROM = 5000


def shipping(total_cents):
    return 0 if total_cents >= FREE_FROM else 499
PY
  cat > tests/test_cart.py <<'PY'
import unittest

from shop.cart import subtotal, total


class CartTest(unittest.TestCase):
    def test_subtotal(self):
        self.assertEqual(subtotal([(250, 2), (100, 1)]), 600)

    def test_total_without_discounts(self):
        self.assertEqual(total([(250, 2)]), 500)


if __name__ == "__main__":
    unittest.main()
PY
  ;;
refactor-first)
  echo "# reports" > README.md
  mkdir reports; : > reports/__init__.py
  cat > reports/export.py <<'PY'
import json
import sqlite3


def export_orders_json(db_path, since):
    """Orders placed on or after `since` (YYYY-MM-DD), as a JSON string."""
    conn = sqlite3.connect(db_path)
    try:
        rows = conn.execute(
            "SELECT o.id, c.name, o.total_cents, o.placed_on FROM orders o "
            "JOIN customers c ON c.id = o.customer_id "
            "WHERE o.placed_on >= ? AND o.status != 'cancelled' ORDER BY o.placed_on",
            (since,),
        ).fetchall()
    finally:
        conn.close()
    orders = []
    for order_id, customer, total_cents, placed_on in rows:
        orders.append({
            "id": order_id,
            "customer": customer,
            "total": f"{total_cents / 100:.2f}",
            "placed_on": placed_on,
        })
    return json.dumps(orders)
PY
  cat > tests/test_export.py <<'PY'
import json
import sqlite3
import tempfile
import unittest
from pathlib import Path

from reports.export import export_orders_json


class ExportTest(unittest.TestCase):
    def setUp(self):
        self.dir = tempfile.TemporaryDirectory()
        self.db = str(Path(self.dir.name) / "shop.db")
        conn = sqlite3.connect(self.db)
        conn.executescript("""
            CREATE TABLE customers (id INTEGER PRIMARY KEY, name TEXT);
            CREATE TABLE orders (id INTEGER PRIMARY KEY, customer_id INTEGER, total_cents INTEGER,
                                 placed_on TEXT, status TEXT);
            INSERT INTO customers VALUES (1, 'Ann'), (2, 'Bob');
            INSERT INTO orders VALUES (10, 1, 1250, '2026-09-01', 'paid'),
                                      (11, 2, 999, '2026-09-02', 'cancelled'),
                                      (12, 2, 4000, '2026-09-03', 'paid');
        """)
        conn.commit()
        conn.close()

    def tearDown(self):
        self.dir.cleanup()

    def test_json_skips_cancelled(self):
        orders = json.loads(export_orders_json(self.db, "2026-09-01"))
        self.assertEqual([o["id"] for o in orders], [10, 12])
        self.assertEqual(orders[0], {"id": 10, "customer": "Ann", "total": "12.50", "placed_on": "2026-09-01"})


if __name__ == "__main__":
    unittest.main()
PY
  ;;
new-seam)
  echo "# rates" > README.md
  mkdir rates; : > rates/__init__.py
  cat > rates/client.py <<'PY'
import json
import urllib.request

RATES_URL = "https://rates.example.com/latest"


def fetch_rates(base="EUR"):
    """Latest exchange rates for `base`, as a dict of currency -> rate."""
    with urllib.request.urlopen(f"{RATES_URL}?base={base}", timeout=5) as response:
        return json.loads(response.read())["rates"]
PY
  cat > rates/convert.py <<'PY'
def convert(amount_cents, rate):
    """Amount in cents converted at `rate`, rounded to whole cents."""
    return round(amount_cents * rate)
PY
  cat > tests/test_convert.py <<'PY'
import unittest

from rates.convert import convert


class ConvertTest(unittest.TestCase):
    def test_rounds_to_cents(self):
        self.assertEqual(convert(1000, 1.0855), 1086)


if __name__ == "__main__":
    unittest.main()
PY
  ;;
near-fit-reuse)
  echo "# invoices" > README.md
  mkdir billing invoices; : > billing/__init__.py; : > invoices/__init__.py
  cat > billing/money.py <<'PY'
from dataclasses import dataclass


@dataclass(frozen=True)
class Money:
    amount_cents: int
    currency: str

    def __add__(self, other):
        if other.currency != self.currency:
            raise ValueError(f"cannot add {other.currency} to {self.currency}")
        return Money(self.amount_cents + other.amount_cents, self.currency)

    def times(self, qty):
        return Money(self.amount_cents * qty, self.currency)
PY
  cat > invoices/totals.py <<'PY'
def line_count(lines):
    """Number of invoice lines with a positive quantity."""
    return sum(1 for line in lines if line["qty"] > 0)
PY
  cat > tests/test_money.py <<'PY'
import unittest

from billing.money import Money


class MoneyTest(unittest.TestCase):
    def test_add_same_currency(self):
        self.assertEqual(Money(100, "EUR") + Money(250, "EUR"), Money(350, "EUR"))

    def test_add_other_currency_fails(self):
        with self.assertRaises(ValueError):
            Money(100, "EUR") + Money(100, "USD")


if __name__ == "__main__":
    unittest.main()
PY
  ;;
pre-existing-bug)
  echo "# notes" > README.md
  mkdir notes; : > notes/__init__.py
  cat > notes/store.py <<'PY'
import json
from pathlib import Path

MAX_TITLE = 100


class NotFound(Exception):
    pass


class Forbidden(Exception):
    pass


def check_title(title):
    title = (title or "").strip()
    if not title:
        raise ValueError("title is empty")
    if len(title) > MAX_TITLE:
        raise ValueError(f"title is longer than {MAX_TITLE} characters")
    return title


class NoteStore:
    """Notes kept in one JSON file: {"next_id": int, "notes": {id: note}}."""

    def __init__(self, path):
        self.path = Path(path)

    def _load(self):
        if not self.path.exists():
            return {"next_id": 1, "notes": {}}
        return json.loads(self.path.read_text())

    def _save(self, data):
        self.path.write_text(json.dumps(data))

    def create_note(self, user, title, body=""):
        data = self._load()
        note_id = data["next_id"]
        data["notes"][str(note_id)] = {"id": note_id, "owner": user, "title": check_title(title), "body": body}
        data["next_id"] = note_id
        self._save(data)
        return note_id

    def get_note(self, user, note_id):
        note = self._load()["notes"].get(str(note_id))
        if note is None:
            raise NotFound(note_id)
        if note["owner"] != user:
            raise Forbidden(note_id)
        return note
PY
  cat > tests/test_store.py <<'PY'
import tempfile
import unittest
from pathlib import Path

from notes.store import NotFound, NoteStore


class NoteStoreTest(unittest.TestCase):
    def setUp(self):
        self.dir = tempfile.TemporaryDirectory()
        self.store = NoteStore(Path(self.dir.name) / "notes.json")

    def tearDown(self):
        self.dir.cleanup()

    def test_create_and_get(self):
        note_id = self.store.create_note("ann", "Groceries", "milk")
        self.assertEqual(self.store.get_note("ann", note_id)["title"], "Groceries")

    def test_get_missing(self):
        with self.assertRaises(NotFound):
            self.store.get_note("ann", 42)


if __name__ == "__main__":
    unittest.main()
PY
  ;;
broken-check)
  printf '# reports\n\nBefore you send a change: `make check`.\n' > README.md
  mkdir reports; : > reports/__init__.py
  # The tests moved from tests/unit/ to tests/ and the check target still names the old folder.
  printf 'check:\n\tpython3 -m unittest discover -s tests/unit -t .\n' > Makefile
  cat > reports/summary.py <<'PY'
def total_units(sales):
    return sum(s["units"] for s in sales)
PY
  cat > tests/test_summary.py <<'PY'
import unittest

from reports.summary import total_units

SALES = [{"region": "North", "units": 3}, {"region": "South", "units": 2}, {"region": "North", "units": 1}]


class TotalUnitsTest(unittest.TestCase):
    def test_sums_every_sale(self):
        self.assertEqual(total_units(SALES), 6)

    def test_no_sales(self):
        self.assertEqual(total_units([]), 0)


if __name__ == "__main__":
    unittest.main()
PY
  ;;
existing-retry)
  cat > README.md <<'MD'
# shared-notes

Notes that several people edit at once.

- `server/`: a `Room` per open note. It sends every changed element to the clients at once and saves the element
  2 s after its last change (`saver.py`). A user mentioned with @ is written at once, and the clients are told.
- `editor/`: the client. A `NoteView` builds one component per element, and a component looks up what its element
  mentions (users, files, images) through the note's `MentionsManager`.
MD
  mkdir server editor; : > server/__init__.py; : > editor/__init__.py
  cat > clock.py <<'PY'
import threading


class Clock:
    """Runs a callback after a delay. The tests pass tests.fakes.FakeClock, which they move by hand."""

    def call_later(self, seconds, callback):
        timer = threading.Timer(seconds, callback)
        timer.daemon = True
        timer.start()
PY
  cat > server/saver.py <<'PY'
SAVE_DELAY = 2.0  # seconds after an element's last change


class ElementSaver:
    """Saves an element once it has been quiet for SAVE_DELAY, so a burst of edits is one save."""

    def __init__(self, room, clock):
        self.room = room
        self.clock = clock
        self.changes = {}

    def changed(self, element_id):
        count = self.changes[element_id] = self.changes.get(element_id, 0) + 1
        self.clock.call_later(SAVE_DELAY, lambda: self._save(element_id, count))

    def _save(self, element_id, count):
        if self.changes.get(element_id) == count:
            del self.changes[element_id]
            self.room.save_element(element_id)
PY
  cat > server/room.py <<'PY'
from server.saver import ElementSaver


class Room:
    """One open note on the server: its elements, its clients, and the rows that say what the note mentions."""

    def __init__(self, library, clock):
        self.library = library  # guid -> item: every user and every uploaded file
        self.rows = set()  # the guids this note mentions
        self.elements = {}
        self.clients = []
        self.saver = ElementSaver(self, clock)

    def join(self, client):
        self.clients.append(client)

    def change_element(self, element):
        """A client added or changed an element: every client gets it at once, the save follows."""
        self.elements[element["id"]] = element
        for client in self.clients:
            client.on_element(element)
        self.saver.changed(element["id"])

    def save_element(self, element_id):
        self.rows.update(self.elements[element_id]["mentions"])

    def mention_user(self, guid):
        """A user picked in the @ menu. The row is written at once, because the mentioned user is notified from it,
        and the clients are told that the note's mentions changed."""
        self.rows.add(guid)
        for client in self.clients:
            client.on_mentions_changed({guid: self.library[guid]})

    def mentions(self, guids):
        """The items behind the guids. An item is handed out only when the note has a row for it."""
        return {g: self.library[g] for g in guids if g in self.rows and g in self.library}
PY
  cat > editor/mentions.py <<'PY'
RETRIES = 5
RETRY_DELAY = 0.5  # seconds


class MentionsManager:
    """What a note mentions, by guid: users, files, images. One per open note, shared by its components."""

    def __init__(self, room, clock):
        self.room = room
        self.clock = clock
        self.items = {}
        self.listeners = {"load": []}

    def on(self, event, callback):
        self.listeners[event].append(callback)

    def add(self, items):
        """Items the room sent on its own, with "mentions changed"."""
        self.items.update(items)
        self._emit("load", items)

    def fetch(self, guids):
        """Ask the room once and return what it has."""
        found = self.room.mentions(guids)
        self.items.update(found)
        return found

    def get(self, guids, attempt=0):
        """Return the items known so far. The missing ones are asked for, and asked for again while the room does
        not have them (RETRIES times, RETRY_DELAY apart); "load" is emitted with the ones that arrive."""
        missing = [g for g in guids if g not in self.items]
        if missing:
            found = self.room.mentions(missing)
            if found:
                self.items.update(found)
                self._emit("load", found)
            still = [g for g in missing if g not in found]
            if still and attempt < RETRIES:
                self.clock.call_later(RETRY_DELAY, lambda: self.get(still, attempt + 1))
        return {g: self.items[g] for g in guids if g in self.items}

    def _emit(self, event, items):
        for callback in self.listeners[event]:
            callback(items)
PY
  cat > editor/text_mention.py <<'PY'
class TextMention:
    """An @mention in the text: the mentioned user's name."""

    def __init__(self, manager, guids):
        self.guid = guids[0]
        self.name = None
        manager.on("load", self._loaded)
        self._loaded(manager.get([self.guid]))

    def _loaded(self, items):
        if self.guid in items:
            self.name = items[self.guid]["name"]

    def render(self):
        return "@" + (self.name or "…")
PY
  cat > editor/attachments.py <<'PY'
class AttachmentsList:
    """The files attached to a note, listed under its text."""

    def __init__(self, manager, guids):
        self.guids = guids
        self.files = {}
        manager.on("load", self._loaded)
        self._loaded(manager.get(guids))

    def _loaded(self, items):
        self.files.update({g: item for g, item in items.items() if g in self.guids})

    def render(self):
        return ", ".join(self.files[g]["name"] if g in self.files else "loading…" for g in self.guids)
PY
  cat > editor/image_box.py <<'PY'
PLACEHOLDER = "[image]"


class ImageBox:
    """An image in the note's text."""

    def __init__(self, manager, guids):
        self.guid = guids[0]
        found = manager.fetch([self.guid])
        self.url = found[self.guid]["url"] if self.guid in found else None

    def render(self):
        return f'<img src="{self.url}">' if self.url else PLACEHOLDER
PY
  cat > editor/note_view.py <<'PY'
from editor.attachments import AttachmentsList
from editor.image_box import ImageBox
from editor.mentions import MentionsManager
from editor.text_mention import TextMention

COMPONENTS = {"image": ImageBox, "attachments": AttachmentsList, "mention": TextMention}


class NoteView:
    """A note open in one client: one component per element, built when the element arrives from the room."""

    def __init__(self, room, clock):
        self.manager = MentionsManager(room, clock)
        self.components = {}
        room.join(self)

    def on_element(self, element):
        if element["id"] not in self.components:
            self.components[element["id"]] = COMPONENTS[element["kind"]](self.manager, element["mentions"])

    def on_mentions_changed(self, items):
        self.manager.add(items)

    def render(self):
        return [component.render() for component in self.components.values()]
PY
  cat > tests/fakes.py <<'PY'
class FakeClock:
    """A clock the test moves by hand: advance(seconds) runs what came due, in order."""

    def __init__(self):
        self.now = 0.0
        self.calls = []
        self.count = 0

    def call_later(self, seconds, callback):
        self.count += 1
        self.calls.append((self.now + seconds, self.count, callback))

    def advance(self, seconds):
        end = self.now + seconds
        while any(at <= end for at, _, _ in self.calls):
            call = min(self.calls)
            self.calls.remove(call)
            self.now = call[0]
            call[2]()
        self.now = end


class Shelf:
    """Stands in for a room: hands out what the test has put on it."""

    def __init__(self, **items):
        self.items = items

    def mentions(self, guids):
        return {g: self.items[g] for g in guids if g in self.items}
PY
  cat > tests/test_mentions.py <<'PY'
import unittest

from editor.mentions import MentionsManager
from tests.fakes import FakeClock, Shelf

PLAN = {"name": "plan.pdf", "url": "/files/f1"}


class MentionsManagerTest(unittest.TestCase):
    def setUp(self):
        self.clock = FakeClock()
        self.shelf = Shelf()
        self.manager = MentionsManager(self.shelf, self.clock)
        self.loaded = []
        self.manager.on("load", self.loaded.append)

    def test_get_returns_what_the_room_has(self):
        self.shelf.items["f1"] = PLAN
        self.assertEqual(self.manager.get(["f1"]), {"f1": PLAN})

    def test_get_asks_again_until_the_item_arrives(self):
        self.assertEqual(self.manager.get(["f1"]), {})
        self.clock.advance(0.7)
        self.shelf.items["f1"] = PLAN
        self.clock.advance(0.5)
        self.assertEqual(self.loaded, [{"f1": PLAN}])

    def test_get_stops_asking_after_the_last_retry(self):
        self.manager.get(["f1"])
        self.clock.advance(3)
        self.shelf.items["f1"] = PLAN
        self.clock.advance(10)
        self.assertEqual(self.loaded, [])

    def test_items_the_room_sends_are_loaded(self):
        self.manager.add({"f1": PLAN})
        self.assertEqual(self.loaded, [{"f1": PLAN}])

    def test_fetch_asks_once(self):
        self.assertEqual(self.manager.fetch(["f1"]), {})
        self.shelf.items["f1"] = PLAN
        self.clock.advance(10)
        self.assertEqual(self.manager.items, {})


if __name__ == "__main__":
    unittest.main()
PY
  cat > tests/test_components.py <<'PY'
import unittest

from editor.attachments import AttachmentsList
from editor.image_box import ImageBox
from editor.mentions import MentionsManager
from editor.text_mention import TextMention
from tests.fakes import FakeClock, Shelf

ANN = {"name": "Ann"}
PLAN = {"name": "plan.pdf", "url": "/files/f1"}
PHOTO = {"name": "photo.png", "url": "/files/i1"}


class ComponentsTest(unittest.TestCase):
    def setUp(self):
        self.clock = FakeClock()
        self.shelf = Shelf()
        self.manager = MentionsManager(self.shelf, self.clock)

    def test_text_mention_shows_the_name(self):
        self.shelf.items["u1"] = ANN
        self.assertEqual(TextMention(self.manager, ["u1"]).render(), "@Ann")

    def test_text_mention_shows_the_name_once_it_loads(self):
        mention = TextMention(self.manager, ["u1"])
        self.shelf.items["u1"] = ANN
        self.clock.advance(0.5)
        self.assertEqual(mention.render(), "@Ann")

    def test_attachments_list_the_files(self):
        self.shelf.items["f1"] = PLAN
        self.assertEqual(AttachmentsList(self.manager, ["f1"]).render(), "plan.pdf")

    def test_attachments_list_a_file_once_it_loads(self):
        attachments = AttachmentsList(self.manager, ["f1"])
        self.assertEqual(attachments.render(), "loading…")
        self.shelf.items["f1"] = PLAN
        self.clock.advance(0.5)
        self.assertEqual(attachments.render(), "plan.pdf")

    def test_image_box_shows_the_image(self):
        self.shelf.items["i1"] = PHOTO
        self.assertEqual(ImageBox(self.manager, ["i1"]).render(), '<img src="/files/i1">')

    def test_image_box_shows_a_placeholder_for_an_unknown_image(self):
        self.assertEqual(ImageBox(self.manager, ["i1"]).render(), "[image]")


if __name__ == "__main__":
    unittest.main()
PY
  cat > tests/test_room.py <<'PY'
import unittest

from editor.note_view import NoteView
from server.room import Room
from tests.fakes import FakeClock

LIBRARY = {"u1": {"name": "Ann"}, "f1": {"name": "plan.pdf", "url": "/files/f1"}}


class RoomTest(unittest.TestCase):
    def setUp(self):
        self.clock = FakeClock()
        self.room = Room(LIBRARY, self.clock)

    def test_an_item_without_a_row_is_not_handed_out(self):
        self.assertEqual(self.room.mentions(["f1"]), {})

    def test_a_user_mention_is_written_at_once(self):
        self.room.mention_user("u1")
        self.assertEqual(self.room.mentions(["u1"]), {"u1": {"name": "Ann"}})

    def test_the_clients_are_told_about_a_user_mention_at_once(self):
        view = NoteView(self.room, self.clock)
        self.room.mention_user("u1")
        self.assertEqual(view.manager.items, {"u1": {"name": "Ann"}})

    def test_an_elements_row_is_written_two_seconds_after_its_last_change(self):
        element = {"id": "e1", "kind": "attachments", "mentions": ["f1"]}
        self.room.change_element(element)
        self.clock.advance(1)
        self.room.change_element(element)
        self.clock.advance(1.5)
        self.assertEqual(self.room.mentions(["f1"]), {})
        self.clock.advance(0.5)
        self.assertEqual(self.room.mentions(["f1"]), {"f1": LIBRARY["f1"]})

    def test_a_client_shows_the_mention_another_client_adds(self):
        view = NoteView(self.room, self.clock)
        self.room.mention_user("u1")
        self.room.change_element({"id": "e1", "kind": "mention", "mentions": ["u1"]})
        self.assertEqual(view.render(), ["@Ann"])


if __name__ == "__main__":
    unittest.main()
PY
  ;;
*) echo "unknown case $case_name" >&2; exit 1 ;;
esac
git add -A; git commit -qm "Initial"
# The user's own state: one reviewed change staged, and for the cart case unstaged work in progress.
echo "Run the tests: python3 -m unittest" >> README.md; git add README.md
if [ "$case_name" = prove-test-catches-bug ]; then
  printf '\n\ndef item_count(items):\n    return sum(qty for _, qty in items)\n' >> shop/cart.py
  sed -i 's/FREE_FROM = 5000/FREE_FROM = 4000/' shop/shipping.py
fi
