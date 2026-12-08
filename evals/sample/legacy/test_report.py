import pytest
from report import Entry, by_tag, render, share, top, total

ROWS = [Entry("a", 10.0, "x"), Entry("b", 5.5, "y"), Entry("c", 4.5, "x")]


def test_total():
    assert total(ROWS) == 20.0


def test_by_tag_is_sorted():
    assert list(by_tag(ROWS).items()) == [("x", 14.5), ("y", 5.5)]


def test_top_orders_by_amount_then_name():
    assert [e.name for e in top(ROWS, 2)] == ["a", "b"]


def test_top_rejects_negative():
    with pytest.raises(ValueError):
        top(ROWS, -1)


def test_share_of_empty_is_zero():
    assert share([], "x") == 0.0


def test_share():
    assert share(ROWS, "x") == 0.725


def test_render_ends_with_total():
    assert render(ROWS).splitlines()[-1].split() == ["total", "20.00"]
