; IEC 61131-3 Structured Text, adapted from the grammar's own queries/tags.scm
; (HeytalePazguato/tree-sitter-iec61131-3-st, MIT). Struct fields, enumerators
; and namespaces are left out: they are not call targets, and a namespace has
; no symgraph kind. So are an INTERFACE's method and property signatures: as
; definitions they would make every call to an implementing METHOD ambiguous.
;
; The grammar has no access modifiers (PUBLIC, PRIVATE, PROTECTED, INTERNAL,
; ABSTRACT, FINAL): in `FUNCTION_BLOCK PUBLIC FB_X` it reads the modifier as the
; name and puts the real name in the ERROR node right after it. Each POU kind
; therefore has two patterns: the name when it is no modifier, and otherwise the
; identifier in that ERROR node. Keywords are case-insensitive, and the class
; spelling keeps the regex valid on Node 20 (no `(?i:)`).

(program_declaration
  name: (identifier) @name) @definition.module

(function_declaration
  name: (identifier) @name
  (#not-match? @name "^([Pp][Uu][Bb][Ll][Ii][Cc]|[Pp][Rr][Ii][Vv][Aa][Tt][Ee]|[Pp][Rr][Oo][Tt][Ee][Cc][Tt][Ee][Dd]|[Ii][Nn][Tt][Ee][Rr][Nn][Aa][Ll]|[Aa][Bb][Ss][Tt][Rr][Aa][Cc][Tt]|[Ff][Ii][Nn][Aa][Ll])$")) @definition.function
(function_declaration
  name: (identifier) @_modifier
  .
  (ERROR (identifier) @name .)
  (#match? @_modifier "^([Pp][Uu][Bb][Ll][Ii][Cc]|[Pp][Rr][Ii][Vv][Aa][Tt][Ee]|[Pp][Rr][Oo][Tt][Ee][Cc][Tt][Ee][Dd]|[Ii][Nn][Tt][Ee][Rr][Nn][Aa][Ll]|[Aa][Bb][Ss][Tt][Rr][Aa][Cc][Tt]|[Ff][Ii][Nn][Aa][Ll])$")) @definition.function

(function_block_declaration
  name: (identifier) @name
  (#not-match? @name "^([Pp][Uu][Bb][Ll][Ii][Cc]|[Pp][Rr][Ii][Vv][Aa][Tt][Ee]|[Pp][Rr][Oo][Tt][Ee][Cc][Tt][Ee][Dd]|[Ii][Nn][Tt][Ee][Rr][Nn][Aa][Ll]|[Aa][Bb][Ss][Tt][Rr][Aa][Cc][Tt]|[Ff][Ii][Nn][Aa][Ll])$")) @definition.class
(function_block_declaration
  name: (identifier) @_modifier
  .
  (ERROR (identifier) @name .)
  (#match? @_modifier "^([Pp][Uu][Bb][Ll][Ii][Cc]|[Pp][Rr][Ii][Vv][Aa][Tt][Ee]|[Pp][Rr][Oo][Tt][Ee][Cc][Tt][Ee][Dd]|[Ii][Nn][Tt][Ee][Rr][Nn][Aa][Ll]|[Aa][Bb][Ss][Tt][Rr][Aa][Cc][Tt]|[Ff][Ii][Nn][Aa][Ll])$")) @definition.class

(method_declaration
  name: (identifier) @name
  (#not-match? @name "^([Pp][Uu][Bb][Ll][Ii][Cc]|[Pp][Rr][Ii][Vv][Aa][Tt][Ee]|[Pp][Rr][Oo][Tt][Ee][Cc][Tt][Ee][Dd]|[Ii][Nn][Tt][Ee][Rr][Nn][Aa][Ll]|[Aa][Bb][Ss][Tt][Rr][Aa][Cc][Tt]|[Ff][Ii][Nn][Aa][Ll])$")) @definition.method
(method_declaration
  name: (identifier) @_modifier
  .
  (ERROR (identifier) @name .)
  (#match? @_modifier "^([Pp][Uu][Bb][Ll][Ii][Cc]|[Pp][Rr][Ii][Vv][Aa][Tt][Ee]|[Pp][Rr][Oo][Tt][Ee][Cc][Tt][Ee][Dd]|[Ii][Nn][Tt][Ee][Rr][Nn][Aa][Ll]|[Aa][Bb][Ss][Tt][Rr][Aa][Cc][Tt]|[Ff][Ii][Nn][Aa][Ll])$")) @definition.method

(interface_declaration
  name: (identifier) @name) @definition.interface

(property_declaration
  name: (identifier) @name) @definition.property

(type_definition
  name: (identifier) @name) @definition.type

; One var_global holds every declaration of its block, and one declaration may
; name several variables (`a, b : INT`): each name is its own definition, else
; they would share one span and all but the first would be dropped. A field
; pattern matches only the first of repeated `names`, so a name is matched by
; what follows it (`,`, `:` or `AT %IX0.0`, perhaps after a comment); the type
; (`: FB_Pump`) never is.
(var_global
  (variable_declaration
    (identifier) @name @definition.variable
    .
    ["," ":" "AT"]))
(var_global
  (variable_declaration
    (identifier) @name @definition.variable
    .
    (comment)
    .
    ["," ":" "AT"]))

; F_Add(...) and fbInstance(...); fbInstance.Method(...) by its member name.
; SUPER^.Init() is left out: by name it would resolve to the overriding Init.
(call_expression
  function: (identifier) @name) @reference.call

(call_expression
  function: (member_access_expression
    object: (_) @_object
    member: (identifier) @name)
  (#not-match? @_object "^[Ss][Uu][Pp][Ee][Rr]\\^$")) @reference.call

; Structural references: a base block, an implemented interface, and the
; block or type a variable is declared as (`fbPump : FB_Pump`).
(function_block_declaration
  extends: (identifier) @name) @reference.class

(function_block_declaration
  implements: (identifier) @name) @reference.implementation

(variable_declaration
  type: (identifier) @name) @reference.class
