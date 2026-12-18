import Verso
import VersoManual

open Verso.Genre
open Verso.Genre.Manual

set_option verso.docstring.allowMissing true
set_option verso.docstring.allowDeprecated true

-- {docstring CONSTANT_NAME} directives are inserted below by InsertConstants.lean.
#doc (Manual) "Mathlib constants" =>
