"""Small GDScript style check matching the project's existing format."""
from pathlib import Path
import sys


def main() -> int:
    root = Path(__file__).resolve().parents[1]
    errors = 0
    for folder in ("scripts", "tests"):
        for path in sorted((root / "game" / folder).rglob("*.gd")):
            for number, line in enumerate(path.read_text(encoding="utf-8").splitlines(), 1):
                prefix = line[:len(line) - len(line.lstrip(" \t"))]
                problem = (
                    "indent with tabs" if " " in prefix
                    else "remove trailing whitespace" if line != line.rstrip(" \t")
                    else None
                )
                if problem:
                    print(f"{path.relative_to(root)}:{number}: {problem}", file=sys.stderr)
                    errors += 1
    return int(errors > 0)


if __name__ == "__main__":
    sys.exit(main())
