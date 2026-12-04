#!/usr/bin/env python3
"""A small dummy program for testing."""

from dataclasses import dataclass


@dataclass
class Item:
    name: str
    price: float
    qty: int = 1

    def total(self) -> float:
        return self.price * self.qty


def fizzbuzz(n: int) -> list[str]:
    out = []
    for i in range(1, n + 1):
        if i % 15 == 0:
            out.append("FizzBuzz")
        elif i % 3 == 0:
            out.append("Fizz")
        elif i % 5 == 0:
            out.append("Buzz")
        else:
            out.append(str(i))
    return out


def greet(name: str = "world") -> str:
    return f"Hello, {name}!"


def main() -> None:
    print(greet())
    print(" ".join(fizzbuzz(15)))

    cart = [Item("apple", 0.5, 4), Item("bread", 2.25), Item("milk", 1.1, 2)]
    for item in cart:
        print(f"{item.name:<6} x{item.qty}  {item.total():6.2f}")
    print(f"{'total':<9} {sum(i.total() for i in cart):6.2f}")


if __name__ == "__main__":
    main()
