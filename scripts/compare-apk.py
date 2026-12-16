#!/usr/bin/env python3
"""Compare two Android app files entry by entry.

    python3 -I compare-apk.py official.apk my-build.apk

An app file is a zip archive. This script computes a SHA-256 for each entry in
both files and reports the entries that differ. The signature is not an entry,
so two builds of the same source by different signers can match in full.

Exit code 0 means that all entries match.
"""
import hashlib
import sys
import zipfile


def digests(path):
    with zipfile.ZipFile(path) as z:
        return {i.filename: (i.file_size, hashlib.sha256(z.read(i.filename)).hexdigest()) for i in z.infolist()}


def main():
    if len(sys.argv) != 3:
        sys.exit(__doc__)
    a, b = digests(sys.argv[1]), digests(sys.argv[2])
    only_a = sorted(set(a) - set(b))
    only_b = sorted(set(b) - set(a))
    different = sorted(k for k in set(a) & set(b) if a[k] != b[k])
    same = len(set(a) & set(b)) - len(different)

    print(f"entries: {len(a)} in the first file, {len(b)} in the second file")
    print(f"identical: {same}")
    for label, names in (("only in the first file", only_a), ("only in the second file", only_b)):
        if names:
            print(f"{label}: {len(names)}")
            for n in names[:20]:
                print(f"  {n}")
    if different:
        print(f"different content: {len(different)}")
        for n in different[:20]:
            print(f"  {n}  ({a[n][0]} bytes, {b[n][0]} bytes)")

    ok = not (only_a or only_b or different)
    print("RESULT: the two files have the same content" if ok else "RESULT: the two files differ")
    sys.exit(0 if ok else 1)


if __name__ == "__main__":
    main()
