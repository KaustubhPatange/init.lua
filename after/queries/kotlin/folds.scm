;; extends

; nvim-treesitter's Kotlin folds only cover bodies ({ }). Also fold
; bracketed lists, comments, multi-line strings and try/catch/finally.

[
  (function_value_parameters)
  (value_arguments)
  (collection_literal)
  (multiline_comment)
  (string_literal)
  (catch_block)
  (finally_block)
] @fold

; The try block has no node of its own: fold from `try` to its closing brace.
; Both tokens share the @fold capture; nvim-ufo folds a multi-node capture
; from its first node to its last. (`#make-range!` would be the usual way,
; but ufo's handler for it errors on nvim 0.11 and drops every fold.)
(try_expression
  "try" @fold
  "}" @fold)
