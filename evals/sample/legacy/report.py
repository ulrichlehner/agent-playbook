"""Small report module that eval task 12 asks to port to TypeScript."""
from dataclasses import dataclass


@dataclass
class Entry:
    name: str
    amount: float
    tag: str = "none"


def total(entries):
    return round(sum(e.amount for e in entries), 2)


def by_tag(entries):
    groups = {}
    for e in entries:
        groups.setdefault(e.tag, []).append(e)
    return {tag: total(items) for tag, items in sorted(groups.items())}


def top(entries, n=3):
    if n < 0:
        raise ValueError("n must not be negative")
    return sorted(entries, key=lambda e: (-e.amount, e.name))[:n]


def share(entries, tag):
    whole = total(entries)
    if whole == 0:
        return 0.0
    return round(by_tag(entries).get(tag, 0.0) / whole, 4)


def render(entries):
    lines = [f"{e.name:<10}{e.amount:>10.2f}  {e.tag}" for e in top(entries, len(entries))]
    lines.append(f"{'total':<10}{total(entries):>10.2f}")
    return "\n".join(lines)
