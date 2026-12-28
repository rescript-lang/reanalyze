The -json output is well-formed when warnings are suppressed.

  $ cat > suppressed.ml <<'EOF'
  > let raises x = if x then raise Not_found else 1
  > EOF
  $ ocamlc -w -a -bin-annot -c suppressed.ml
  $ cp suppressed.ml kept.ml
  $ ocamlc -w -a -bin-annot -c kept.ml

Dead code analysis.

  $ reanalyze.exe -json -suppress suppressed.ml,kept.ml -dce-cmt .
  [
  ]
  $ reanalyze.exe -json -suppress suppressed.ml -dce-cmt .
  [
  {
    "name": "Warning Dead Module",
    "kind": "warning",
    "file": "kept.ml",
    "range": [-1,0,-1,0],
    "message": "+kept is a dead module as all its items are dead."
  },
  {
    "name": "Warning Dead Value",
    "kind": "warning",
    "file": "kept.ml",
    "range": [0,0,0,47],
    "message": "+raises is never used",
    "annotate": { "line": 0, "character": 47, "text": "@dead ", "action": "Suppress dead code warning"}
  }
  ]

Exception analysis.

  $ reanalyze.exe -json -suppress suppressed.ml,kept.ml -exception-cmt .
  [
  ]
  $ reanalyze.exe -json -suppress suppressed.ml -exception-cmt .
  [
  {
    "name": "Exception Analysis",
    "kind": "warning",
    "file": "kept.ml",
    "range": [0,4,0,10],
    "message": "raises might raise Not_found (kept.ml:1:25) and is not annotated with [@raises Not_found]",
    "annotate": { "line": 0, "character": 0, "text": "[@raises Not_found]\n", "action": "Add [@raises] annotation"}
  }
  ]
