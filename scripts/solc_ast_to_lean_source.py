#!/usr/bin/env python3
"""Render solc Solidity AST as Lean source-semantics AST.

This is a harness frontend, not trusted semantics.  It asks pinned solc for the
analyzed Solidity AST, translates the supported source nodes into
`SolidCore.Solidity` syntax, and then the normal Lean checker/interpreter must
accept and execute the result.
"""

from __future__ import annotations
import argparse
import importlib.util
import json
from pathlib import Path
import re
import shutil
import subprocess
import sys
from typing import Any, Sequence


# Load by exact sibling path: this script is also imported with importlib.
_cache_spec = importlib.util.spec_from_file_location(
    "solidity_harness_cache", Path(__file__).with_name("harness_cache.py"))
assert _cache_spec and _cache_spec.loader
_CACHE = importlib.util.module_from_spec(_cache_spec)
_cache_spec.loader.exec_module(_CACHE)


class ImportError(Exception):
    pass


FUNCTION_PARAM_COUNT_BY_ID: dict[int, int] = {}

# Maps a FunctionDefinition AST id to its declared name. Populated per module so
# that a user-defined operator node (`BinaryOperation`/`UnaryOperation` with a
# non-null `function` field = solc's resolved operator function) can be lowered
# to an ordinary internal call of that operator function.
FUNCTION_NAME_BY_ID: dict[int, str] = {}


SUPPORTED_NODE_TYPES: set[str] = {'AssemblyIdiom', 'Assignment', 'ArrayTypeName', 'BinaryOperation', 'Block', 'Break', 'Conditional', 'Continue', 'ContractDefinition', 'DoWhileStatement', 'ElementaryTypeName', 'ElementaryTypeNameExpression', 'EmitStatement', 'EnumDefinition', 'EnumValue', 'ErrorDefinition', 'EventDefinition', 'ExpressionStatement', 'ForStatement', 'FunctionCall', 'FunctionCallOptions', 'FunctionDefinition', 'FunctionTypeName', 'Identifier', 'IdentifierPath', 'IfStatement', 'IndexAccess', 'IndexRangeAccess', 'InheritanceSpecifier', 'Literal', 'Mapping', 'MemberAccess', 'ModifierDefinition', 'ModifierInvocation', 'NewExpression', 'OverrideSpecifier', 'ParameterList', 'PlaceholderStatement', 'PragmaDirective', 'Return', 'RevertStatement', 'SourceUnit', 'StructDefinition', 'TupleExpression', 'TryCatchClause', 'TryStatement', 'UncheckedBlock', 'UnaryOperation', 'UserDefinedTypeName', 'UserDefinedValueTypeDefinition', 'UsingForDirective', 'VariableDeclaration', 'VariableDeclarationStatement', 'WhileStatement'}
METADATA_NODE_TYPES: set[str] = {'StructuredDocumentation'}
EXCLUDED_NODE_TYPES: dict[str, str] = {'ImportDirective': 'import resolution is intentionally out of scope', 'InlineAssembly': 'inline assembly/Yul is intentionally out of scope'}
SOURCE_CHILD_FIELDS: set[tuple[str, str]] = {('ArrayTypeName', 'baseType'), ('ArrayTypeName', 'length'), ('Assignment', 'leftHandSide'), ('Assignment', 'rightHandSide'), ('BinaryOperation', 'leftExpression'), ('BinaryOperation', 'rightExpression'), ('Block', 'statements'), ('Conditional', 'condition'), ('Conditional', 'falseExpression'), ('Conditional', 'trueExpression'), ('ContractDefinition', 'baseContracts'), ('ContractDefinition', 'nodes'), ('DoWhileStatement', 'body'), ('DoWhileStatement', 'condition'), ('ElementaryTypeNameExpression', 'typeName'), ('EmitStatement', 'eventCall'), ('EnumDefinition', 'members'), ('ErrorDefinition', 'parameters'), ('EventDefinition', 'parameters'), ('ExpressionStatement', 'expression'), ('ForStatement', 'body'), ('ForStatement', 'condition'), ('ForStatement', 'initializationExpression'), ('ForStatement', 'loopExpression'), ('FunctionCall', 'arguments'), ('FunctionCall', 'expression'), ('FunctionCallOptions', 'expression'), ('FunctionCallOptions', 'options'), ('FunctionDefinition', 'body'), ('FunctionDefinition', 'modifiers'), ('FunctionDefinition', 'overrides'), ('FunctionDefinition', 'parameters'), ('FunctionDefinition', 'returnParameters'), ('FunctionTypeName', 'parameterTypes'), ('FunctionTypeName', 'returnParameterTypes'), ('IfStatement', 'condition'), ('IfStatement', 'falseBody'), ('IfStatement', 'trueBody'), ('IndexAccess', 'baseExpression'), ('IndexAccess', 'indexExpression'), ('IndexRangeAccess', 'baseExpression'), ('IndexRangeAccess', 'endExpression'), ('IndexRangeAccess', 'startExpression'), ('InheritanceSpecifier', 'arguments'), ('InheritanceSpecifier', 'baseName'), ('Mapping', 'keyType'), ('Mapping', 'valueType'), ('MemberAccess', 'expression'), ('ModifierDefinition', 'body'), ('ModifierDefinition', 'overrides'), ('ModifierDefinition', 'parameters'), ('ModifierInvocation', 'arguments'), ('ModifierInvocation', 'modifierName'), ('NewExpression', 'typeName'), ('OverrideSpecifier', 'overrides'), ('ParameterList', 'parameters'), ('Return', 'expression'), ('RevertStatement', 'errorCall'), ('SourceUnit', 'nodes'), ('StructDefinition', 'members'), ('TryCatchClause', 'block'), ('TryCatchClause', 'parameters'), ('TryStatement', 'clauses'), ('TryStatement', 'externalCall'), ('TupleExpression', 'components'), ('UnaryOperation', 'subExpression'), ('UncheckedBlock', 'statements'), ('UserDefinedTypeName', 'pathNode'), ('UserDefinedValueTypeDefinition', 'underlyingType'), ('UsingForDirective', 'functionList.definition'), ('UsingForDirective', 'functionList.function'), ('UsingForDirective', 'libraryName'), ('UsingForDirective', 'typeName'), ('VariableDeclaration', 'overrides'), ('VariableDeclaration', 'typeName'), ('VariableDeclaration', 'value'), ('VariableDeclarationStatement', 'declarations'), ('VariableDeclarationStatement', 'initialValue'), ('WhileStatement', 'body'), ('WhileStatement', 'condition')}
METADATA_CHILD_FIELDS: set[tuple[str, str]] = {('ContractDefinition', 'documentation'), ('EnumDefinition', 'documentation'), ('ErrorDefinition', 'documentation'), ('EventDefinition', 'documentation'), ('FunctionDefinition', 'documentation'), ('ModifierDefinition', 'documentation'), ('StructDefinition', 'documentation'), ('VariableDeclaration', 'documentation')}
SOURCE_SCALAR_FIELDS: set[tuple[str, str]] = {('AssemblyIdiom', 'idiom'), ('AssemblyIdiom', 'lean'), ('AssemblyIdiom', 'slot'), ('AssemblyIdiom', 'target'), ('Assignment', 'operator'), ('BinaryOperation', 'operator'), ('ContractDefinition', 'abstract'), ('ContractDefinition', 'contractKind'), ('ContractDefinition', 'name'), ('ElementaryTypeName', 'name'), ('ElementaryTypeName', 'stateMutability'), ('EnumDefinition', 'name'), ('EnumValue', 'name'), ('ErrorDefinition', 'name'), ('EventDefinition', 'anonymous'), ('EventDefinition', 'name'), ('FunctionCall', 'names'), ('FunctionCallOptions', 'names'), ('FunctionDefinition', 'kind'), ('FunctionDefinition', 'name'), ('FunctionDefinition', 'stateMutability'), ('FunctionDefinition', 'virtual'), ('FunctionDefinition', 'visibility'), ('FunctionTypeName', 'stateMutability'), ('FunctionTypeName', 'visibility'), ('Identifier', 'name'), ('IdentifierPath', 'name'), ('Literal', 'hexValue'), ('Literal', 'kind'), ('Literal', 'subdenomination'), ('Literal', 'value'), ('MemberAccess', 'memberName'), ('ModifierDefinition', 'name'), ('ModifierDefinition', 'virtual'), ('PragmaDirective', 'literals'), ('StructDefinition', 'name'), ('TryCatchClause', 'errorName'), ('TupleExpression', 'components'), ('TupleExpression', 'isInlineArray'), ('UnaryOperation', 'operator'), ('UnaryOperation', 'prefix'), ('UserDefinedValueTypeDefinition', 'name'), ('UsingForDirective', 'functionList.operator'), ('UsingForDirective', 'global'), ('VariableDeclaration', 'constant'), ('VariableDeclaration', 'indexed'), ('VariableDeclaration', 'mutability'), ('VariableDeclaration', 'name'), ('VariableDeclaration', 'stateVariable'), ('VariableDeclaration', 'storageLocation'), ('VariableDeclaration', 'visibility'), ('VariableDeclarationStatement', 'declarations')}
ANALYSIS_SCALAR_FIELDS: set[tuple[str, str]] = {('ArrayTypeName', 'typeDescriptions.typeIdentifier'), ('ArrayTypeName', 'typeDescriptions.typeString'), ('Assignment', 'isConstant'), ('Assignment', 'isLValue'), ('Assignment', 'isPure'), ('Assignment', 'lValueRequested'), ('Assignment', 'typeDescriptions.typeIdentifier'), ('Assignment', 'typeDescriptions.typeString'), ('BinaryOperation', 'commonType.typeIdentifier'), ('BinaryOperation', 'commonType.typeString'), ('BinaryOperation', 'isConstant'), ('BinaryOperation', 'isLValue'), ('BinaryOperation', 'isPure'), ('BinaryOperation', 'lValueRequested'), ('BinaryOperation', 'function'), ('BinaryOperation', 'typeDescriptions.typeIdentifier'), ('BinaryOperation', 'typeDescriptions.typeString'), ('Conditional', 'isConstant'), ('Conditional', 'isLValue'), ('Conditional', 'isPure'), ('Conditional', 'lValueRequested'), ('Conditional', 'typeDescriptions.typeIdentifier'), ('Conditional', 'typeDescriptions.typeString'), ('ContractDefinition', 'fullyImplemented'), ('ElementaryTypeName', 'typeDescriptions.typeIdentifier'), ('ElementaryTypeName', 'typeDescriptions.typeString'), ('ElementaryTypeNameExpression', 'argumentTypes.typeIdentifier'), ('ElementaryTypeNameExpression', 'argumentTypes.typeString'), ('ElementaryTypeNameExpression', 'isConstant'), ('ElementaryTypeNameExpression', 'isLValue'), ('ElementaryTypeNameExpression', 'isPure'), ('ElementaryTypeNameExpression', 'lValueRequested'), ('ElementaryTypeNameExpression', 'typeDescriptions.typeIdentifier'), ('ElementaryTypeNameExpression', 'typeDescriptions.typeString'), ('ForStatement', 'isSimpleCounterLoop'), ('FunctionCall', 'argumentTypes.typeIdentifier'), ('FunctionCall', 'argumentTypes.typeString'), ('FunctionCall', 'isConstant'), ('FunctionCall', 'isLValue'), ('FunctionCall', 'isPure'), ('FunctionCall', 'kind'), ('FunctionCall', 'lValueRequested'), ('FunctionCall', 'tryCall'), ('FunctionCall', 'typeDescriptions.typeIdentifier'), ('FunctionCall', 'typeDescriptions.typeString'), ('FunctionCallOptions', 'argumentTypes.typeIdentifier'), ('FunctionCallOptions', 'argumentTypes.typeString'), ('FunctionCallOptions', 'isConstant'), ('FunctionCallOptions', 'isLValue'), ('FunctionCallOptions', 'isPure'), ('FunctionCallOptions', 'lValueRequested'), ('FunctionCallOptions', 'typeDescriptions.typeIdentifier'), ('FunctionCallOptions', 'typeDescriptions.typeString'), ('FunctionDefinition', 'implemented'), ('FunctionTypeName', 'typeDescriptions.typeIdentifier'), ('FunctionTypeName', 'typeDescriptions.typeString'), ('Identifier', 'argumentTypes.typeIdentifier'), ('Identifier', 'argumentTypes.typeString'), ('Identifier', 'typeDescriptions.typeIdentifier'), ('Identifier', 'typeDescriptions.typeString'), ('IndexAccess', 'argumentTypes.typeIdentifier'), ('IndexAccess', 'argumentTypes.typeString'), ('IndexAccess', 'isConstant'), ('IndexAccess', 'isLValue'), ('IndexAccess', 'isPure'), ('IndexAccess', 'lValueRequested'), ('IndexAccess', 'typeDescriptions.typeIdentifier'), ('IndexAccess', 'typeDescriptions.typeString'), ('IndexRangeAccess', 'isConstant'), ('IndexRangeAccess', 'isLValue'), ('IndexRangeAccess', 'isPure'), ('IndexRangeAccess', 'lValueRequested'), ('IndexRangeAccess', 'typeDescriptions.typeIdentifier'), ('IndexRangeAccess', 'typeDescriptions.typeString'), ('Literal', 'isConstant'), ('Literal', 'isLValue'), ('Literal', 'isPure'), ('Literal', 'lValueRequested'), ('Literal', 'typeDescriptions.typeIdentifier'), ('Literal', 'typeDescriptions.typeString'), ('Mapping', 'typeDescriptions.typeIdentifier'), ('Mapping', 'typeDescriptions.typeString'), ('MemberAccess', 'argumentTypes.typeIdentifier'), ('MemberAccess', 'argumentTypes.typeString'), ('MemberAccess', 'isConstant'), ('MemberAccess', 'isLValue'), ('MemberAccess', 'isPure'), ('MemberAccess', 'lValueRequested'), ('MemberAccess', 'typeDescriptions.typeIdentifier'), ('MemberAccess', 'typeDescriptions.typeString'), ('ModifierInvocation', 'kind'), ('NewExpression', 'argumentTypes.typeIdentifier'), ('NewExpression', 'argumentTypes.typeString'), ('NewExpression', 'isConstant'), ('NewExpression', 'isLValue'), ('NewExpression', 'isPure'), ('NewExpression', 'lValueRequested'), ('NewExpression', 'typeDescriptions.typeIdentifier'), ('NewExpression', 'typeDescriptions.typeString'), ('TupleExpression', 'argumentTypes.typeIdentifier'), ('TupleExpression', 'argumentTypes.typeString'), ('TupleExpression', 'isConstant'), ('TupleExpression', 'isLValue'), ('TupleExpression', 'isPure'), ('TupleExpression', 'lValueRequested'), ('TupleExpression', 'typeDescriptions.typeIdentifier'), ('TupleExpression', 'typeDescriptions.typeString'), ('UnaryOperation', 'function'), ('UnaryOperation', 'isConstant'), ('UnaryOperation', 'isLValue'), ('UnaryOperation', 'isPure'), ('UnaryOperation', 'lValueRequested'), ('UnaryOperation', 'typeDescriptions.typeIdentifier'), ('UnaryOperation', 'typeDescriptions.typeString'), ('UserDefinedTypeName', 'typeDescriptions.typeIdentifier'), ('UserDefinedTypeName', 'typeDescriptions.typeString'), ('VariableDeclaration', 'typeDescriptions.typeIdentifier'), ('VariableDeclaration', 'typeDescriptions.typeString')}
METADATA_SCALAR_FIELDS: set[tuple[str, str]] = {('Mapping', 'keyName'), ('Mapping', 'keyNameLocation'), ('Mapping', 'valueName'), ('Mapping', 'valueNameLocation'), ('ModifierDefinition', 'baseModifiers'), ('ModifierDefinition', 'visibility'), ('SourceUnit', 'absolutePath'), ('SourceUnit', 'license'), ('StructDefinition', 'visibility'), ('StructuredDocumentation', 'text'), ('VariableDeclarationStatement', 'assignments')}
METADATA_SCALAR_FIELD_SUFFIXES: set[str] = {'baseFunctions', 'canonicalName', 'contractDependencies', 'errorSelector', 'eventSelector', 'functionReturnParameters', 'functionSelector', 'id', 'linearizedBaseContracts', 'memberLocation', 'nameLocation', 'nameLocations', 'overloadedDeclarations', 'referencedDeclaration', 'scope', 'src', 'usedErrors', 'usedEvents'}
SOURCE_SCALAR_VALUE_DOMAINS: dict[tuple[str, str], set[Any]] = {
    ('AssemblyIdiom', 'idiom'): {'bubbleReturnData', 'callNoOutput', 'memoryArrayRetype', 'optionalReturnCall', 'panicRevert', 'pureYul', 'returnDataCopy', 'returnDataSize', 'revertBytes', 'staticcallBoolUint32', 'staticcallUint8', 'storageSlotBind', 'storageSlotBindVar', 'transientYul', 'typedDataHash'},
    ('Assignment', 'operator'): {'=', '+=', '-=', '*=', '/=', '%=', '&=', '|=', '^=', '<<=', '>>='},
    ('BinaryOperation', 'operator'): {'+', '-', '*', '/', '%', '**', '==', '!=', '<', '>', '<=', '>=', '&&', '||', '&', '|', '^', '<<', '>>'},
    ('ContractDefinition', 'abstract'): {False, True},
    ('ContractDefinition', 'contractKind'): {'contract', 'interface', 'library'},
    ('ElementaryTypeName', 'stateMutability'): {'nonpayable', 'payable'},
    ('EventDefinition', 'anonymous'): {False, True},
    ('FunctionDefinition', 'kind'): {'constructor', 'fallback', 'freeFunction', 'function', 'receive'},
    ('FunctionDefinition', 'stateMutability'): {'nonpayable', 'payable', 'pure', 'view'},
    ('FunctionDefinition', 'virtual'): {False, True},
    ('FunctionDefinition', 'visibility'): {'external', 'internal', 'private', 'public'},
    ('FunctionTypeName', 'stateMutability'): {'nonpayable', 'payable', 'pure', 'view'},
    ('FunctionTypeName', 'visibility'): {'external', 'internal'},
    ('Literal', 'kind'): {'bool', 'hexString', 'number', 'string', 'unicodeString'},
    ('Literal', 'subdenomination'): {'days', 'ether', 'gwei', 'hours', 'minutes', 'seconds', 'weeks', 'wei'},
    ('TupleExpression', 'isInlineArray'): {False, True},
    ('TryCatchClause', 'errorName'): {'', 'Error', 'Panic'},
    ('UnaryOperation', 'operator'): {'!', '-', '--', '++', 'delete', '~'},
    ('UnaryOperation', 'prefix'): {False, True},
    ('UsingForDirective', 'global'): {False, True},
    ('VariableDeclaration', 'constant'): {False, True},
    ('VariableDeclaration', 'indexed'): {False, True},
    ('VariableDeclaration', 'mutability'): {'constant', 'immutable', 'mutable'},
    ('VariableDeclaration', 'stateVariable'): {False, True},
    ('VariableDeclaration', 'storageLocation'): {'calldata', 'default', 'memory', 'storage', 'transient'},
    ('VariableDeclaration', 'visibility'): {'internal', 'private', 'public'},
}


def fail(message: str) -> None:
    raise ImportError(message)


def resolve_executable(name: str) -> str:
    if "/" in name:
        return name
    return shutil.which(name) or name


def lean_string(value: str) -> str:
    # `ensure_ascii=False` emits the ACTUAL Unicode characters (Lean reads the
    # generated source as UTF-8) instead of `\uXXXX` escapes.  Default
    # `ensure_ascii=True` encodes non-BMP code points (e.g. emoji, U+1F600) as a
    # UTF-16 surrogate PAIR (`😀`); Lean 4 does not recombine
    # surrogate escapes, so each becomes a null char and the string decodes to
    # the wrong bytes.  `json.dumps` still escapes quotes/backslashes/control
    # characters correctly with `ensure_ascii=False`, so ordinary string
    # literals (including `\"`, `\\`, `\n`) import unchanged.  The importer forces
    # UTF-8 stdout in `main` so the emitted characters reach Lean intact.
    return json.dumps(value, ensure_ascii=False)


def lean_list(items: Sequence[str]) -> str:
    return "[" + ", ".join(items) + "]"


def lean_option(value: str | None) -> str:
    if value is None:
        return "none"
    return f"some {value}"


def namespace_segments(namespace: str) -> list[str]:
    segments = namespace.split(".")
    if not segments or any(not re.fullmatch("[A-Za-z_][A-Za-z0-9_']*", s) for s in segments):
        fail(f"invalid Lean namespace {namespace!r}")
    return segments


def source_key(path: Path) -> str:
    return path.as_posix()


def path_from_segments(segments: Sequence[str]) -> str:
    if not segments or any(not segment for segment in segments):
        fail("empty path segment")
    return "{ segments := " + lean_list([lean_string(segment) for segment in segments]) + " }"


def path_from_name(name: str) -> str:
    return path_from_segments([name])


def path_from_node(node: dict[str, Any]) -> str:
    node_type = node.get("nodeType")
    if node_type == "Identifier":
        name = node.get("name")
        if not isinstance(name, str):
            fail("Identifier path missing name")
        return path_from_name(name)
    if node_type in ("IdentifierPath", "UserDefinedTypeName"):
        name = node.get("name") or node.get("pathNode", {}).get("name")
        if not isinstance(name, str):
            fail(f"{node_type} missing name")
        return path_from_segments(name.split("."))
    if node_type == "MemberAccess":
        expression = node.get("expression")
        member = node.get("memberName")
        if not isinstance(expression, dict) or not isinstance(member, str):
            fail("MemberAccess path missing expression or memberName")
        base = node_path_segments(expression)
        return path_from_segments([*base, member])
    fail(f"unsupported path node {node_type!r}")


def node_path_segments(node: dict[str, Any]) -> list[str]:
    node_type = node.get("nodeType")
    if node_type == "Identifier":
        name = node.get("name")
        if not isinstance(name, str):
            fail("Identifier path missing name")
        return [name]
    if node_type in ("IdentifierPath", "UserDefinedTypeName"):
        name = node.get("name") or node.get("pathNode", {}).get("name")
        if not isinstance(name, str):
            fail(f"{node_type} missing name")
        return name.split(".")
    if node_type == "MemberAccess":
        expression = node.get("expression")
        member = node.get("memberName")
        if not isinstance(expression, dict) or not isinstance(member, str):
            fail("MemberAccess path missing expression or memberName")
        return [*node_path_segments(expression), member]
    fail(f"unsupported path node {node_type!r}")


def iter_node_types(value: Any) -> list[str]:
    found: list[str] = []

    def go(item: Any) -> None:
        if isinstance(item, dict):
            node_type = item.get("nodeType")
            if isinstance(node_type, str):
                found.append(node_type)
            for child in item.values():
                go(child)
        elif isinstance(item, list):
            for child in item:
                go(child)

    go(value)
    return found


def node_type_counts(value: Any) -> dict[str, int]:
    counts: dict[str, int] = {}
    for node_type in iter_node_types(value):
        counts[node_type] = counts.get(node_type, 0) + 1
    return dict(sorted(counts.items()))


def node_type_status(node_type: str) -> str:
    if node_type in SUPPORTED_NODE_TYPES:
        return "supported"
    if node_type in METADATA_NODE_TYPES:
        return "metadata"
    if node_type in EXCLUDED_NODE_TYPES or node_type.startswith("Yul"):
        return "excluded"
    return "unimplemented"


def child_field_key(parent_type: str, field_path: str) -> str:
    return f"{parent_type}.{field_path}"


def child_field_status(parent_type: str, field_path: str) -> str:
    field = (parent_type, field_path)
    if field in SOURCE_CHILD_FIELDS:
        return "source"
    if field in METADATA_CHILD_FIELDS:
        return "metadata"
    return "unclassified"


def scalar_field_status(parent_type: str, field_path: str) -> str:
    field = (parent_type, field_path)
    if field in SOURCE_SCALAR_FIELDS:
        return "source"
    if field in ANALYSIS_SCALAR_FIELDS:
        return "analysis"
    if field in METADATA_SCALAR_FIELDS:
        return "metadata"
    if field_path in METADATA_SCALAR_FIELD_SUFFIXES:
        return "metadata"
    if field_path.startswith("exportedSymbols."):
        return "metadata"
    if field_path.startswith("internalFunctionIDs."):
        return "metadata"
    return "unclassified"


def iter_child_edges(value: Any) -> list[tuple[str, str, str]]:
    edges: list[tuple[str, str, str]] = []

    def collect(parent_type: str, item: Any, field_path: str) -> None:
        if isinstance(item, dict):
            child_type = item.get("nodeType")
            if isinstance(child_type, str):
                edges.append((parent_type, field_path, child_type))
                walk(item)
                return
            for key, child in item.items():
                next_path = f"{field_path}.{key}" if field_path else key
                collect(parent_type, child, next_path)
        elif isinstance(item, list):
            for child in item:
                collect(parent_type, child, field_path)

    def walk(item: Any) -> None:
        if isinstance(item, dict):
            node_type = item.get("nodeType")
            if isinstance(node_type, str):
                for key, child in item.items():
                    if key != "nodeType":
                        collect(node_type, child, key)
                return
            for child in item.values():
                walk(child)
        elif isinstance(item, list):
            for child in item:
                walk(child)

    walk(value)
    return edges


def scalar_value_repr(value: Any) -> str:
    return json.dumps(value, sort_keys=True)


def iter_scalar_fields(value: Any) -> list[tuple[str, str, Any]]:
    fields: list[tuple[str, str, Any]] = []

    def is_scalar(item: Any) -> bool:
        return item is None or isinstance(item, (str, int, float, bool))

    def collect(parent_type: str, item: Any, field_path: str) -> None:
        if isinstance(item, dict):
            if isinstance(item.get("nodeType"), str):
                return
            for key, child in item.items():
                next_path = f"{field_path}.{key}" if field_path else key
                collect(parent_type, child, next_path)
        elif isinstance(item, list):
            for child in item:
                if isinstance(child, dict):
                    if isinstance(child.get("nodeType"), str):
                        continue
                    collect(parent_type, child, field_path)
                elif is_scalar(child):
                    fields.append((parent_type, field_path, child))
                else:
                    fields.append((parent_type, field_path, child))
        elif is_scalar(item):
            fields.append((parent_type, field_path, item))
        else:
            fields.append((parent_type, field_path, item))

    def walk(item: Any) -> None:
        if isinstance(item, dict):
            node_type = item.get("nodeType")
            if isinstance(node_type, str):
                for key, child in item.items():
                    if key != "nodeType":
                        collect(node_type, child, key)
                for child in item.values():
                    walk(child)
                return
            for child in item.values():
                walk(child)
        elif isinstance(item, list):
            for child in item:
                walk(child)

    walk(value)
    return fields


def child_field_counts(value: Any) -> dict[str, dict[str, int]]:
    counts: dict[str, dict[str, int]] = {}
    for parent_type, field_path, child_type in iter_child_edges(value):
        key = child_field_key(parent_type, field_path)
        children = counts.setdefault(key, {})
        children[child_type] = children.get(child_type, 0) + 1
    return {key: dict(sorted(children.items())) for key, children in sorted(counts.items())}


def scalar_field_counts(value: Any) -> dict[str, int]:
    counts: dict[str, int] = {}
    for parent_type, field_path, _field_value in iter_scalar_fields(value):
        key = child_field_key(parent_type, field_path)
        counts[key] = counts.get(key, 0) + 1
    return dict(sorted(counts.items()))


def source_scalar_value_counts(value: Any) -> dict[str, dict[str, int]]:
    counts: dict[str, dict[str, int]] = {}
    for parent_type, field_path, field_value in iter_scalar_fields(value):
        field = (parent_type, field_path)
        if field not in SOURCE_SCALAR_VALUE_DOMAINS:
            continue
        key = child_field_key(parent_type, field_path)
        values = counts.setdefault(key, {})
        value_key = scalar_value_repr(field_value)
        values[value_key] = values.get(value_key, 0) + 1
    return {key: dict(sorted(values.items())) for key, values in sorted(counts.items())}


def unknown_source_scalar_value_counts(value: Any) -> dict[str, dict[str, int]]:
    counts: dict[str, dict[str, int]] = {}
    for parent_type, field_path, field_value in iter_scalar_fields(value):
        domain = SOURCE_SCALAR_VALUE_DOMAINS.get((parent_type, field_path))
        if domain is None or field_value in domain:
            continue
        key = child_field_key(parent_type, field_path)
        values = counts.setdefault(key, {})
        value_key = scalar_value_repr(field_value)
        values[value_key] = values.get(value_key, 0) + 1
    return {key: dict(sorted(values.items())) for key, values in sorted(counts.items())}


def child_field_coverage(value: Any) -> dict[str, Any]:
    counts = child_field_counts(value)
    by_status = {
        "source": {},
        "metadata": {},
        "unclassified": {},
    }
    for key, children in counts.items():
        parent_type, _, field_path = key.partition(".")
        by_status[child_field_status(parent_type, field_path)][key] = children
    return {
        "childFields": counts,
        "sourceChildFields": by_status["source"],
        "metadataChildFields": by_status["metadata"],
        "unclassifiedChildFields": by_status["unclassified"],
    }


def scalar_field_coverage(value: Any) -> dict[str, Any]:
    counts = scalar_field_counts(value)
    by_status = {
        "source": {},
        "analysis": {},
        "metadata": {},
        "unclassified": {},
    }
    for key, count in counts.items():
        parent_type, _, field_path = key.partition(".")
        by_status[scalar_field_status(parent_type, field_path)][key] = count
    return {
        "scalarFields": counts,
        "sourceScalarFields": by_status["source"],
        "analysisScalarFields": by_status["analysis"],
        "metadataScalarFields": by_status["metadata"],
        "unclassifiedScalarFields": by_status["unclassified"],
        "sourceScalarValues": source_scalar_value_counts(value),
        "unknownSourceScalarValues": unknown_source_scalar_value_counts(value),
    }


def frontend_coverage(ast: dict[str, Any]) -> dict[str, Any]:
    counts = node_type_counts(ast)
    by_status = {
        "supported": {},
        "metadata": {},
        "excluded": {},
        "unimplemented": {},
    }
    for node_type, count in counts.items():
        by_status[node_type_status(node_type)][node_type] = count
    return {
        "nodeTypes": counts,
        "supported": by_status["supported"],
        "metadata": by_status["metadata"],
        "excluded": by_status["excluded"],
        "unimplemented": by_status["unimplemented"],
        **child_field_coverage(ast),
        **scalar_field_coverage(ast),
    }


# ---------------------------------------------------------------------------
# Inline-assembly idioms (docs/assembly-idioms.md)
#
# General inline assembly stays EXCLUDED (`EXCLUDED_NODE_TYPES`). An
# `InlineAssembly` node is accepted only when its Yul AST, its
# `externalReferences`, and the shape of its enclosing function structurally
# match an entry of the CLOSED registry `ASSEMBLY_IDIOMS` below. A matched
# node is rewritten IN PLACE (right after solc's AST is loaded, in
# `run_solc_ast`) into a synthetic `AssemblyIdiom` node carrying only the
# idiom's meaning; it has no Yul children, so every consumer of the AST (the
# renderer, the coverage audit, the contest gate) sees the same tree and an
# unmatched block keeps failing with the unchanged exclusion reason.
#
# Matching keys on node types, declaration ids (`externalReferences`) and
# solc's analysed types — never on identifier spelling or source text.
# ---------------------------------------------------------------------------

ASSEMBLY_MEMORY_SAFE_DOC = "@solidity memory-safe-assembly"
UINT256_LIMIT = 1 << 256


def _asm_annotations_ok(node: dict[str, Any]) -> bool:
    """Only the memory-safe annotations (flag or NatSpec form) are allowed."""
    flags = node.get("flags")
    if flags not in (None, [], ["memory-safe"]):
        return False
    doc = node.get("documentation")
    if doc is None:
        return True
    if isinstance(doc, dict):
        doc = doc.get("text")
    return isinstance(doc, str) and doc.strip() == ASSEMBLY_MEMORY_SAFE_DOC


def _asm_reference_at(node: dict[str, Any], yul_node: dict[str, Any]) -> dict[str, Any] | None:
    src = yul_node.get("src")
    refs = [ref for ref in node.get("externalReferences", [])
            if isinstance(ref, dict) and ref.get("src") == src]
    return refs[0] if len(refs) == 1 else None


def _plain_number_literal_value(text: Any) -> int | None:
    """Value of a plain decimal/hex number literal (no unit, no exponent)."""
    if not isinstance(text, str):
        return None
    text = text.replace("_", "")
    try:
        if re.fullmatch(r"0x[0-9a-fA-F]+", text):
            value = int(text, 16)
        elif re.fullmatch(r"[0-9]+", text):
            value = int(text, 10)
        else:
            return None
    except ValueError:
        return None
    return value if value < UINT256_LIMIT else None


def _asm_constant_slot_value(declaration: Any) -> int | None:
    """A `bytes32`/`uint256` constant initialised by a plain number literal
    (the only constants Yul may reference, inlined by solc as their value).
    Narrower `bytesN` constants are left-aligned on the Yul stack and are not
    part of this idiom."""
    if not isinstance(declaration, dict) or declaration.get("nodeType") != "VariableDeclaration":
        return None
    if declaration.get("constant") is not True:
        return None
    type_id = (declaration.get("typeDescriptions") or {}).get("typeIdentifier")
    if type_id not in ("t_bytes32", "t_uint256"):
        return None
    value = declaration.get("value")
    if not isinstance(value, dict) or value.get("nodeType") != "Literal":
        return None
    if value.get("kind") != "number" or value.get("subdenomination") is not None:
        return None
    return _plain_number_literal_value(value.get("value"))


def match_storage_slot_bind(node: dict[str, Any], function: dict[str, Any] | None,
                            declarations: dict[int, dict[str, Any]]) -> dict[str, Any] | None:
    """ERC-7201 namespaced-storage getter (OpenZeppelin Contracts 5.x):

        function _getS() private pure returns (S storage $) {
            assembly { $.slot := LOCATION }      // or a number literal
        }

    The block is ONE `YulAssignment` of the sole return parameter's `.slot`
    (a struct storage pointer) from a number literal or a reference to a
    `bytes32`/`uint256` number-literal constant; the function has no
    parameters or modifiers, is `pure`/`view`, and its body is exactly the
    block. Meaning: the returned pointer refers to the struct at that slot.
    """
    if function is None or function.get("nodeType") != "FunctionDefinition":
        return None
    if function.get("kind") not in ("function", "freeFunction"):
        return None
    if function.get("stateMutability") not in ("pure", "view"):
        return None
    if function.get("modifiers"):
        return None
    params = (function.get("parameters") or {}).get("parameters")
    returns = (function.get("returnParameters") or {}).get("parameters")
    body = function.get("body") or {}
    if params != [] or not isinstance(returns, list) or len(returns) != 1:
        return None
    if body.get("statements") != [node]:
        return None
    ret = returns[0]
    ret_type = (ret.get("typeDescriptions") or {}).get("typeIdentifier", "")
    if ret.get("storageLocation") != "storage" or not (
            ret_type.startswith("t_struct$") and ret_type.endswith("_storage_ptr")):
        return None
    if not isinstance(ret.get("name"), str) or not ret.get("name"):
        return None
    if not _asm_annotations_ok(node):
        return None
    block = node.get("AST") or {}
    statements = block.get("statements")
    if block.get("nodeType") != "YulBlock" or not isinstance(statements, list) or len(statements) != 1:
        return None
    assignment = statements[0]
    if not isinstance(assignment, dict) or assignment.get("nodeType") != "YulAssignment":
        return None
    targets = assignment.get("variableNames")
    value = assignment.get("value")
    if not isinstance(targets, list) or len(targets) != 1 or not isinstance(value, dict):
        return None
    target = targets[0]
    if not isinstance(target, dict) or target.get("nodeType") != "YulIdentifier":
        return None
    target_ref = _asm_reference_at(node, target)
    if target_ref is None or target_ref.get("declaration") != ret.get("id"):
        return None
    if target_ref.get("isSlot") is not True or target_ref.get("isOffset") is not False \
            or target_ref.get("suffix") != "slot":
        return None
    expected_refs = 1
    if value.get("nodeType") == "YulLiteral":
        if value.get("kind") != "number":
            return None
        slot = _plain_number_literal_value(value.get("value"))
    elif value.get("nodeType") == "YulIdentifier":
        value_ref = _asm_reference_at(node, value)
        if value_ref is None or value_ref.get("isSlot") or value_ref.get("isOffset") \
                or value_ref.get("suffix") is not None:
            return None
        slot = _asm_constant_slot_value(declarations.get(value_ref.get("declaration")))
        expected_refs = 2
    else:
        return None
    if slot is None or len(node.get("externalReferences", [])) != expected_refs:
        return None
    return {"idiom": "storageSlotBind", "target": ret["name"], "slot": str(slot)}


# --- memory-free Yul (`pureYul`) --------------------------------------------

# Yul builtin -> (Lean constructor, arity). Only pure word functions: no
# memory, storage, transient storage, calls, logs or environment reads.
PURE_YUL_BUILTINS: dict[str, tuple[str, int]] = {
    "add": ("YulBuiltin.add", 2), "sub": ("YulBuiltin.sub", 2),
    "mul": ("YulBuiltin.mul", 2), "div": ("YulBuiltin.div", 2),
    "mod": ("YulBuiltin.mod", 2), "addmod": ("YulBuiltin.addmod", 3),
    "mulmod": ("YulBuiltin.mulmod", 3), "lt": ("YulBuiltin.lt", 2),
    "gt": ("YulBuiltin.gt", 2), "eq": ("YulBuiltin.eq", 2),
    "iszero": ("YulBuiltin.iszero", 1), "and": ("YulBuiltin.and", 2),
    "or": ("YulBuiltin.or", 2), "xor": ("YulBuiltin.xor", 2),
    "not": ("YulBuiltin.not", 1), "shl": ("YulBuiltin.shl", 2),
    "shr": ("YulBuiltin.shr", 2),
}
# builtins whose result is always 0 or 1
_YUL_BOOLEAN_BUILTINS = {"lt", "gt", "eq", "iszero"}
# builtins that keep 0/1 inputs in 0/1
_YUL_BOOLEAN_PRESERVING = {"and", "or", "xor"}


class _NoMatch(Exception):
    pass


def _value_type_view(type_id: Any, declarations: dict[int, dict[str, Any]] | None = None,
                     scope_name: str | None = None) -> str | None:
    """`YulWordView` of a Solidity value type, from solc's type identifier
    (a user-defined value type through its definition's underlying type)."""
    if not isinstance(type_id, str):
        return None
    m = re.fullmatch(r"t_userDefinedValueType\$_\w+_\$(\d+)", type_id)
    if m and declarations is not None:
        definition = declarations.get(int(m.group(1)))
        if not isinstance(definition, dict) or definition.get("nodeType") != "UserDefinedValueTypeDefinition":
            return None
        canonical = definition.get("canonicalName")
        underlying = ((definition.get("underlyingType") or {}).get("typeDescriptions") or {}).get("typeIdentifier")
        inner = _value_type_view(underlying)
        if not isinstance(canonical, str) or inner is None:
            return None
        segments = canonical.split(".")
        # Inside the contract or library declaring it, the type is named
        # unqualified (as the source would name it there).
        if len(segments) == 2 and segments[0] == scope_name:
            segments = segments[1:]
        return f"(YulWordView.udvt {lean_list([lean_string(x) for x in segments])} {inner})"
    if re.fullmatch(r"t_uint\d+", type_id):
        return "YulWordView.uint"
    if re.fullmatch(r"t_int\d+", type_id):
        return "YulWordView.int"
    if type_id == "t_bool":
        return "YulWordView.bool"
    if type_id in ("t_address", "t_address_payable"):
        return "YulWordView.address"
    if re.fullmatch(r"t_bytes\d+", type_id):
        return "YulWordView.fixedBytes"
    return None


_YUL_TARGETS = {"t_uint256": "YulTarget.uint256", "t_int256": "YulTarget.int256",
                "t_bytes32": "YulTarget.bytes32", "t_bool": "YulTarget.bool"}


def _function_local(declaration: Any, function: dict[str, Any] | None) -> bool:
    """A parameter, return parameter or local variable of `function` (not a
    state variable or constant)."""
    if function is None or not isinstance(declaration, dict):
        return False
    if declaration.get("nodeType") != "VariableDeclaration":
        return False
    if declaration.get("stateVariable") or declaration.get("constant"):
        return False
    return declaration.get("scope") in _scope_ids(function)


def _scope_ids(function: dict[str, Any]) -> set[int]:
    """Ids of `function` and every block nested in it (solc's `scope` of a
    local declaration is its enclosing function or block)."""
    found: set[int] = set()

    def go(item: Any) -> None:
        if isinstance(item, dict):
            if isinstance(item.get("id"), int) and item.get("nodeType") in (
                    "FunctionDefinition", "ModifierDefinition", "Block", "UncheckedBlock",
                    "ForStatement", "TryCatchClause"):
                found.add(item["id"])
            for child in item.values():
                go(child)
        elif isinstance(item, list):
            for child in item:
                go(child)

    go(function)
    return found


class _PureYulTranslator:
    """Translate a memory-free Yul block to `List YulStmt` Lean source."""

    def __init__(self, node: dict[str, Any], function: dict[str, Any] | None,
                 declarations: dict[int, dict[str, Any]], transient: bool = False):
        self.transient = transient
        self.transient_ops = 0
        self.node = node
        self.function = function
        self.declarations = declarations
        self.scopes: list[dict[str, int]] = []
        self.next_local = 0
        self.used_refs = 0

    def scope_name(self) -> str | None:
        """Name of the contract or library enclosing the function."""
        scope = (self.function or {}).get("scope")
        contract = self.declarations.get(scope) if isinstance(scope, int) else None
        return contract.get("name") if isinstance(contract, dict) else None

    def local(self, name: str) -> int | None:
        for scope in reversed(self.scopes):
            if name in scope:
                return scope[name]
        return None

    def external(self, ident: dict[str, Any]) -> dict[str, Any]:
        ref = _asm_reference_at(self.node, ident)
        if ref is None or ref.get("isSlot") or ref.get("isOffset") \
                or ref.get("suffix") is not None:
            raise _NoMatch
        declaration = self.declarations.get(ref.get("declaration"))
        if not _function_local(declaration, self.function):
            raise _NoMatch
        self.used_refs += 1
        return declaration

    def expr(self, e: Any) -> tuple[str, bool]:
        """(Lean term, whether the value is always 0 or 1)."""
        if not isinstance(e, dict):
            raise _NoMatch
        kind = e.get("nodeType")
        if kind == "YulLiteral":
            if e.get("kind") != "number":
                raise _NoMatch
            value = _plain_number_literal_value(e.get("value"))
            if value is None:
                raise _NoMatch
            return f"(YulExpr.lit {value})", value in (0, 1)
        if kind == "YulIdentifier":
            name = e.get("name")
            index = self.local(name) if isinstance(name, str) else None
            if index is not None:
                if _asm_reference_at(self.node, e) is not None:
                    raise _NoMatch
                return f"(YulExpr.var {index})", False
            declaration = self.external(e)
            view = _value_type_view((declaration.get("typeDescriptions") or {}).get("typeIdentifier"),
                                    self.declarations if self.transient else None,
                                    self.scope_name())
            if view is None:
                raise _NoMatch
            return (f"(YulExpr.ext {lean_string(declaration['name'])} {view})",
                    view == "YulWordView.bool")
        if kind == "YulFunctionCall":
            fn = (e.get("functionName") or {}).get("name")
            args = e.get("arguments")
            if fn not in PURE_YUL_BUILTINS or not isinstance(args, list):
                raise _NoMatch
            ctor, arity = PURE_YUL_BUILTINS[fn]
            if len(args) != arity:
                raise _NoMatch
            parts = [self.expr(arg) for arg in args]
            boolean = fn in _YUL_BOOLEAN_BUILTINS or (
                fn in _YUL_BOOLEAN_PRESERVING and all(b for _, b in parts))
            return f"(YulExpr.call {ctor} {lean_list([t for t, _ in parts])})", boolean
        raise _NoMatch

    def block(self, statements: Any) -> list[str]:
        if not isinstance(statements, list):
            raise _NoMatch
        self.scopes.append({})
        try:
            return [self.stmt(s) for s in statements]
        finally:
            self.scopes.pop()

    def stmt(self, s: Any) -> str:
        if not isinstance(s, dict):
            raise _NoMatch
        kind = s.get("nodeType")
        if kind == "YulVariableDeclaration":
            variables = s.get("variables")
            if not isinstance(variables, list) or len(variables) != 1:
                raise _NoMatch
            name = variables[0].get("name")
            if not isinstance(name, str) or variables[0].get("type") not in (None, ""):
                raise _NoMatch
            value = s.get("value")
            term = "none" if value is None else f"(some {self.expr(value)[0]})"
            index = self.next_local
            self.next_local += 1
            self.scopes[-1][name] = index
            return f"(YulStmt.letVar {index} {term})"
        if kind == "YulExpressionStatement" and self.transient:
            call = s.get("expression") or {}
            if (call.get("nodeType") != "YulFunctionCall"
                    or (call.get("functionName") or {}).get("name") != "tstore"
                    or len(call.get("arguments") or []) != 2):
                raise _NoMatch
            slot, value = (self.expr(a)[0] for a in call["arguments"])
            self.transient_ops += 1
            return f"(YulStmt.tstore {slot} {value})"
        if kind == "YulAssignment":
            targets = s.get("variableNames")
            if not isinstance(targets, list) or len(targets) != 1:
                raise _NoMatch
            target = targets[0]
            raw = s.get("value") or {}
            if (self.transient and raw.get("nodeType") == "YulFunctionCall"
                    and (raw.get("functionName") or {}).get("name") == "tload"):
                args = raw.get("arguments") or []
                if len(args) != 1 or (self.local(target.get("name")) is not None
                                      and _asm_reference_at(self.node, target) is None):
                    raise _NoMatch
                slot = self.expr(args[0])[0]
                declaration = self.external(target)
                type_id = (declaration.get("typeDescriptions") or {}).get("typeIdentifier")
                target_ctor = dict(_YUL_TARGETS, t_address="YulTarget.address").get(type_id)
                if target_ctor is None:
                    raise _NoMatch
                self.transient_ops += 1
                return (f"(YulStmt.assignExtTload {lean_string(declaration['name'])} "
                        f"{target_ctor} {slot})")
            value, boolean = self.expr(s.get("value"))
            index = self.local(target.get("name"))
            if index is not None and _asm_reference_at(self.node, target) is None:
                return f"(YulStmt.assignVar {index} {value})"
            declaration = self.external(target)
            type_id = (declaration.get("typeDescriptions") or {}).get("typeIdentifier")
            target_ctor = _YUL_TARGETS.get(type_id)
            if target_ctor is None or (target_ctor == "YulTarget.bool" and not boolean):
                raise _NoMatch
            return (f"(YulStmt.assignExt {lean_string(declaration['name'])} "
                    f"{target_ctor} {value})")
        if kind == "YulIf":
            cond = self.expr(s.get("condition"))[0]
            body = s.get("body") or {}
            if body.get("nodeType") != "YulBlock":
                raise _NoMatch
            return f"(YulStmt.ifThen {cond} {lean_list(self.block(body.get('statements')))})"
        if kind == "YulBlock":
            return f"(YulStmt.block {lean_list(self.block(s.get('statements')))})"
        raise _NoMatch


def match_pure_yul(node: dict[str, Any], function: dict[str, Any] | None,
                   declarations: dict[int, dict[str, Any]]) -> dict[str, Any] | None:
    """A memory-free Yul block (OpenZeppelin `SafeCast.toUint(bool)`,
    `Math.mul512`, the `Math.mulDiv` remainder/twos steps, `Math.tryMul`):

        assembly { u := iszero(iszero(b)) }

    Statements: single-variable `let`, single-target assignment, `if`, nested
    blocks. Expressions: number literals, Yul locals, and the pure word
    builtins of `PURE_YUL_BUILTINS`. Every external reference is a plain read
    or write (no `.slot`/`.offset`) of a value-typed parameter, return or
    local of the enclosing function; an assigned Solidity variable is
    `uint256`, `int256`, `bytes32`, or a `bool` given an expression that is
    always 0 or 1. Meaning: that computation in `unchecked` `uint256`
    Solidity with Yul's results (`AsmIdiom.pureYul`)."""
    if not _asm_annotations_ok(node):
        return None
    block = node.get("AST") or {}
    if block.get("nodeType") != "YulBlock":
        return None
    translator = _PureYulTranslator(node, function, declarations)
    try:
        body = translator.block(block.get("statements"))
    except _NoMatch:
        return None
    if not body or translator.used_refs != len(node.get("externalReferences", [])):
        return None
    return {"idiom": "pureYul", "lean": f"AsmIdiom.pureYul {lean_list(body)}"}


def match_transient_yul(node: dict[str, Any], function: dict[str, Any] | None,
                        declarations: dict[int, dict[str, Any]]) -> dict[str, Any] | None:
    """`pureYul` plus transient storage (OpenZeppelin `TransientSlot`,
    offset addressing `tstore(add(base, i), v)` / `x := tload(add(base, i))`):
    expression statements `tstore(slot, value)` and assignments
    `x := tload(slot)` to a Solidity variable (`uint256`, `int256`,
    `bytes32`, `bool`, `address`), with slots and values in the `pureYul`
    subset; user-defined value types read through their underlying type. At
    least one transient access. Meaning: `AsmIdiom.transientYul`."""
    if not _asm_annotations_ok(node):
        return None
    block = node.get("AST") or {}
    if block.get("nodeType") != "YulBlock":
        return None
    translator = _PureYulTranslator(node, function, declarations, transient=True)
    try:
        body = translator.block(block.get("statements"))
    except _NoMatch:
        return None
    if not body or translator.transient_ops == 0 \
            or translator.used_refs != len(node.get("externalReferences", [])):
        return None
    return {"idiom": "transientYul", "lean": f"AsmIdiom.transientYul {lean_list(body)}"}


def match_storage_slot_bind_var(node: dict[str, Any], function: dict[str, Any] | None,
                                declarations: dict[int, dict[str, Any]]) -> dict[str, Any] | None:
    """ERC-7201 getter with the slot in a variable (OpenZeppelin >= 5.3
    `Initializable`, `StorageSlot.getXSlot(bytes32 slot)`):

        function _getS() private pure returns (S storage $) {
            bytes32 slot = _slot();
            assembly { $.slot := slot }
        }
        function getAddressSlot(bytes32 slot) internal pure returns (AddressSlot storage r) {
            assembly { r.slot := slot }
        }

    As `storageSlotBind`, except that the value is a `YulIdentifier` naming a
    `bytes32`/`uint256` parameter or local of the function (no suffix), the
    function may have parameters, and statements may precede the block,
    which must be the LAST statement of the body. Meaning: the returned
    pointer refers to the struct at the slot the variable holds when the
    block runs."""
    if function is None or function.get("nodeType") != "FunctionDefinition":
        return None
    if function.get("kind") not in ("function", "freeFunction"):
        return None
    if function.get("stateMutability") not in ("pure", "view"):
        return None
    if function.get("modifiers"):
        return None
    returns = (function.get("returnParameters") or {}).get("parameters")
    statements = (function.get("body") or {}).get("statements")
    if not isinstance(returns, list) or len(returns) != 1:
        return None
    if not isinstance(statements, list) or not statements or statements[-1] is not node:
        return None
    ret = returns[0]
    ret_type = (ret.get("typeDescriptions") or {}).get("typeIdentifier", "")
    if ret.get("storageLocation") != "storage" or not (
            ret_type.startswith("t_struct$") and ret_type.endswith("_storage_ptr")):
        return None
    if not isinstance(ret.get("name"), str) or not ret.get("name"):
        return None
    if not _asm_annotations_ok(node):
        return None
    block = node.get("AST") or {}
    body = block.get("statements")
    if block.get("nodeType") != "YulBlock" or not isinstance(body, list) or len(body) != 1:
        return None
    assignment = body[0]
    if not isinstance(assignment, dict) or assignment.get("nodeType") != "YulAssignment":
        return None
    targets = assignment.get("variableNames")
    value = assignment.get("value")
    if not isinstance(targets, list) or len(targets) != 1 or not isinstance(value, dict):
        return None
    target_ref = _asm_reference_at(node, targets[0])
    if target_ref is None or target_ref.get("declaration") != ret.get("id"):
        return None
    if target_ref.get("isSlot") is not True or target_ref.get("isOffset") is not False \
            or target_ref.get("suffix") != "slot":
        return None
    if value.get("nodeType") != "YulIdentifier":
        return None
    value_ref = _asm_reference_at(node, value)
    if value_ref is None or value_ref.get("isSlot") or value_ref.get("isOffset") \
            or value_ref.get("suffix") is not None:
        return None
    declaration = declarations.get(value_ref.get("declaration"))
    if not _function_local(declaration, function):
        return None
    if declaration is ret:
        return None
    if (declaration.get("typeDescriptions") or {}).get("typeIdentifier") not in ("t_bytes32", "t_uint256"):
        return None
    if len(node.get("externalReferences", [])) != 2:
        return None
    return {"idiom": "storageSlotBindVar",
            "lean": f"AsmIdiom.storageSlotBindVar {lean_string(ret['name'])} "
                    f"{lean_string(declaration['name'])}"}


# --- template idioms ----------------------------------------------------------
#
# Fixed OpenZeppelin blocks are matched against a CANONICAL rendering of their
# Yul AST: statements joined by `;`, `{...}` for blocks, number literals in
# decimal, string literals as `hex:<hexValue>`, Yul locals as `%0, %1, ...`
# (declaration order) and external references as roles `@0, @1, ...` (order
# of first occurrence, one role per Solidity declaration). The template must
# equal the rendering exactly; each role must then satisfy its type rule.
# Matching is on structure, never on source text or identifier spelling.


def _canonical_yul(node: dict[str, Any]) -> tuple[str, list[dict[str, Any]]] | None:
    roles: list[int] = []
    role_decls: list[dict[str, Any]] = []
    locals_: list[dict[str, int]] = []
    counter = [0]

    def ident(e: dict[str, Any]) -> str:
        name = e.get("name")
        ref = _asm_reference_at(node, e)
        if ref is None:
            for scope in reversed(locals_):
                if name in scope:
                    return f"%{scope[name]}"
            raise _NoMatch
        if ref.get("isSlot") or ref.get("isOffset") or ref.get("suffix") is not None:
            raise _NoMatch
        decl = ref.get("declaration")
        if decl not in roles:
            roles.append(decl)
        return f"@{roles.index(decl)}"

    def expr(e: Any) -> str:
        if not isinstance(e, dict):
            raise _NoMatch
        kind = e.get("nodeType")
        if kind == "YulLiteral":
            if e.get("kind") == "number":
                value = _plain_number_literal_value(e.get("value"))
                if value is None:
                    raise _NoMatch
                return str(value)
            if e.get("kind") == "string" and isinstance(e.get("hexValue"), str):
                return "hex:" + e["hexValue"]
            raise _NoMatch
        if kind == "YulIdentifier":
            return ident(e)
        if kind == "YulFunctionCall":
            name = (e.get("functionName") or {}).get("name")
            if not isinstance(name, str):
                raise _NoMatch
            return name + "(" + ",".join(expr(a) for a in e.get("arguments") or []) + ")"
        raise _NoMatch

    def block(statements: Any) -> str:
        if not isinstance(statements, list):
            raise _NoMatch
        locals_.append({})
        try:
            return ";".join(stmt(s) for s in statements)
        finally:
            locals_.pop()

    def stmt(s: Any) -> str:
        if not isinstance(s, dict):
            raise _NoMatch
        kind = s.get("nodeType")
        if kind == "YulVariableDeclaration":
            names = []
            for var in s.get("variables") or []:
                locals_[-1][var.get("name")] = counter[0]
                names.append(f"%{counter[0]}")
                counter[0] += 1
            value = s.get("value")
            return "let " + ",".join(names) + ("" if value is None else " := " + expr(value))
        if kind == "YulAssignment":
            targets = ",".join(ident(t) for t in s.get("variableNames") or [])
            return targets + " := " + expr(s.get("value"))
        if kind == "YulExpressionStatement":
            return expr(s.get("expression"))
        if kind == "YulIf":
            return "if " + expr(s.get("condition")) + " {" + block((s.get("body") or {}).get("statements")) + "}"
        if kind == "YulBlock":
            return "{" + block(s.get("statements")) + "}"
        raise _NoMatch

    ast = node.get("AST") or {}
    if ast.get("nodeType") != "YulBlock":
        return None
    try:
        text = block(ast.get("statements"))
    except _NoMatch:
        return None
    for decl in roles:
        role_decls.append(decl)
    return text, role_decls


def _role_type(declaration: dict[str, Any]) -> str:
    return (declaration.get("typeDescriptions") or {}).get("typeIdentifier") or ""


def _is_address_like(declaration: dict[str, Any]) -> bool:
    t = _role_type(declaration)
    return t in ("t_address", "t_address_payable") or t.startswith("t_contract$")


ROLE_RULES: dict[str, Any] = {
    "address": _is_address_like,
    "uint256": lambda d: _role_type(d) == "t_uint256",
    "uint32": lambda d: _role_type(d) == "t_uint32",
    "uint8": lambda d: _role_type(d) == "t_uint8",
    "bool": lambda d: _role_type(d) == "t_bool",
    "bytes4": lambda d: _role_type(d) == "t_bytes4",
    "bytes32": lambda d: _role_type(d) == "t_bytes32",
    "bytesMemory": lambda d: _role_type(d) == "t_bytes_memory_ptr",
    "bytes32ArrayMemory": lambda d: _role_type(d) == "t_array$_t_bytes32_$dyn_memory_ptr",
    "addressOrWordArrayMemory": lambda d: _retype_element(_role_type(d)) is not None,
}


def _match_template(node: dict[str, Any], function: dict[str, Any] | None,
                    declarations: dict[int, dict[str, Any]], template: str,
                    roles: Sequence[str]) -> list[dict[str, Any]] | None:
    """The role declarations of a block whose canonical rendering is
    `template`, each a function-local declaration satisfying its rule."""
    if function is None or not _asm_annotations_ok(node):
        return None
    rendered = _canonical_yul(node)
    if rendered is None or rendered[0] != template or len(rendered[1]) != len(roles):
        return None
    found = []
    for decl_id, rule in zip(rendered[1], roles):
        decl = declarations.get(decl_id)
        if not _function_local(decl, function) or not ROLE_RULES[rule](decl):
            return None
        found.append(decl)
    if len({d["id"] for d in found}) != len(found):
        return None
    return found


PANIC_TEMPLATE = "mstore(0,1313373041);mstore(32,@0);revert(28,36)"


def match_panic_revert(node, function, declarations):
    """OpenZeppelin `Panic.panic(uint256 code)`:
    `mstore(0x00, 0x4e487b71) mstore(0x20, code) revert(0x1c, 0x24)` with
    `code` a `uint256` local. Meaning: revert with `Panic(code)`."""
    found = _match_template(node, function, declarations, PANIC_TEMPLATE, ["uint256"])
    if found is None:
        return None
    return {"idiom": "panicRevert", "lean": f"AsmIdiom.panicRevert {lean_string(found[0]['name'])}"}


def _optional_return_template(arg_kinds: Sequence[str]) -> str:
    """SafeERC20 v5.7 `_safeTransfer`/`_safeTransferFrom`/`_safeApprove` body
    for selector arguments of the given kinds (`address` masked, `uint256`
    plain); role order: selector, args..., success, token, bubble."""
    stores = []
    for i, kind in enumerate(arg_kinds):
        arg = f"@{i + 1}"
        stores.append(f"mstore({4 + 32 * i},{'and(' + arg + ',shr(96,not(0)))' if kind == 'address' else arg})")
    n = len(arg_kinds)
    success, token, bubble = f"@{n + 1}", f"@{n + 2}", f"@{n + 3}"
    size = 4 + 32 * n
    tail = ";mstore(96,0)" if n == 3 else ""
    return ("let %0 := mload(64);mstore(0,@0);" + ";".join(stores) +
            f";{success} := call(gas(),{token},0,0,{size},0,32)"
            f";if iszero(and({success},eq(mload(0),1))) {{"
            f"if and(iszero({success}),{bubble}) {{returndatacopy(%0,0,returndatasize());revert(%0,returndatasize())}}"
            f";{success} := and({success},and(iszero(returndatasize()),gt(extcodesize({token}),0)))}}"
            f";mstore(64,%0){tail}")


OPTIONAL_RETURN_SHAPES = (["address", "uint256"], ["address", "address", "uint256"])


def match_optional_return_call(node, function, declarations):
    """OpenZeppelin v5.7 SafeERC20 `_safeTransfer` / `_safeApprove`
    (`selector, address, uint256`) and `_safeTransferFrom`
    (`selector, address, address, uint256`): call `token` with the selector
    and arguments, success iff the call succeeded and either the first
    returned word (over the scratch word the calldata left in memory) is 1,
    or nothing was returned and `token` has code; on a failed call with
    `bubble` set, revert with the callee's returndata."""
    for kinds in OPTIONAL_RETURN_SHAPES:
        roles = ["bytes4"] + list(kinds) + ["bool", "address", "bool"]
        found = _match_template(node, function, declarations,
                                _optional_return_template(kinds), roles)
        if found is None:
            continue
        names = [lean_string(d["name"]) for d in found]
        selector, args, (success, token, bubble) = names[0], names[1:-3], names[-3:]
        return {"idiom": "optionalReturnCall",
                "lean": f"AsmIdiom.optionalReturnCall {token} {selector} {lean_list(args)} {success} {bubble}"}
    return None


STATICCALL_BOOL_UINT32_TEMPLATE = (
    "mstore(0,0);mstore(32,0);if staticcall(gas(),@0,add(@1,32),mload(@1),0,64) "
    "{@2 := mload(0);@3 := mload(32);@3 := mul(@3,iszero(shr(32,@3)))}")


def match_staticcall_bool_uint32(node, function, declarations):
    """OpenZeppelin `AuthorityUtils.canCallWithDelay`: staticcall `target`
    with the `bytes memory` calldata; on success `flag` is the first returned
    word (zero-padded to 64 bytes) as a bool and `delay` the second if it
    fits in 32 bits, else 0; on failure both keep their values."""
    found = _match_template(node, function, declarations, STATICCALL_BOOL_UINT32_TEMPLATE,
                            ["address", "bytesMemory", "bool", "uint32"])
    if found is None:
        return None
    t, d, f, de = (lean_string(x["name"]) for x in found)
    return {"idiom": "staticcallBoolUint32", "lean": f"AsmIdiom.staticcallBoolUint32 {t} {d} {f} {de}"}


_RETYPE_ELEMENTS = {"t_address": "(Ty.address false)", "t_uint256": "(Ty.uint 256)",
                    "t_bytes32": "(Ty.bytesN 32)"}


def _retype_element(type_id: str) -> str | None:
    m = re.fullmatch(r"t_array\$_(t_[a-z0-9]+)_\$dyn_memory_ptr", type_id)
    if m is None:
        return None
    elem = m.group(1)
    if elem in _RETYPE_ELEMENTS:
        return _RETYPE_ELEMENTS[elem]
    n = re.fullmatch(r"t_bytes(\d+)", elem)
    if n and 1 <= int(n.group(1)) <= 32:
        return f"(Ty.bytesN {int(n.group(1))})"
    return None


def match_memory_array_retype(node, function, declarations):
    """OpenZeppelin `EnumerableSet.values` for `AddressSet`/`UintSet`/
    `Bytes4Set`/`Bytes32Set`: `assembly { result := store }` with `store` a
    `bytes32[] memory` local and `result` an `address[]`/`uint256[]`/
    `bytesN[]` memory local, the block followed by `return result;` as the
    function's last statement (so neither array is used after the alias is
    made). Meaning: `result` holds `store`'s elements converted to its
    element type (values a set stored from that type convert back exactly)."""
    found = _match_template(node, function, declarations, "@0 := @1",
                            ["addressOrWordArrayMemory", "bytes32ArrayMemory"])
    if found is None:
        return None
    result, store = found
    element = _retype_element(_role_type(result))
    if element is None:
        return None
    statements = (function.get("body") or {}).get("statements") or []
    if len(statements) < 2 or statements[-2] is not node:
        return None
    last = statements[-1]
    returned = last.get("expression") if isinstance(last, dict) else None
    if not (isinstance(last, dict) and last.get("nodeType") == "Return"
            and isinstance(returned, dict) and returned.get("nodeType") == "Identifier"
            and returned.get("referencedDeclaration") == result.get("id")):
        return None
    return {"idiom": "memoryArrayRetype",
            "lean": f"AsmIdiom.memoryArrayRetype {lean_string(result['name'])} "
                    f"{lean_string(store['name'])} {element}"}


STATICCALL_UINT8_TEMPLATE = (
    "mstore(0,@0);@1 := staticcall(gas(),@2,0,4,0,32);"
    "@1 := and(and(@1,gt(returndatasize(),31)),lt(mload(0),256));@3 := mul(@1,mload(0))")


def match_staticcall_uint8(node, function, declarations):
    """OpenZeppelin v5.7 `SafeERC20.tryGetDecimals`: staticcall `token` with
    the 4-byte `selector`; `success` iff the call succeeded, returned at least
    32 bytes and the first word is below 256; `value` is that word if so,
    else 0."""
    found = _match_template(node, function, declarations, STATICCALL_UINT8_TEMPLATE,
                            ["bytes4", "bool", "address", "uint8"])
    if found is None:
        return None
    sel, success, token, value = (lean_string(x["name"]) for x in found)
    return {"idiom": "staticcallUint8",
            "lean": f"AsmIdiom.staticcallUint8 {token} {sel} {success} {value}"}


TYPED_DATA_HASH_TEMPLATE = (
    "let %0 := mload(64);mstore(%0,hex:1901);mstore(add(%0,2),@0);"
    "mstore(add(%0,34),@1);@2 := keccak256(%0,66)")


def match_typed_data_hash(node, function, declarations):
    """OpenZeppelin `MessageHashUtils.toTypedDataHash`: `digest` is the
    keccak256 of `0x1901 ‖ domainSeparator ‖ structHash` (EIP-712)."""
    found = _match_template(node, function, declarations, TYPED_DATA_HASH_TEMPLATE,
                            ["bytes32", "bytes32", "bytes32"])
    if found is None:
        return None
    domain, struct_hash, digest = (lean_string(x["name"]) for x in found)
    return {"idiom": "typedDataHash",
            "lean": f"AsmIdiom.typedDataHash {digest} {domain} {struct_hash}"}


def match_call_no_output(node, function, declarations):
    """OpenZeppelin v5.6+ `LowLevelCall.callNoReturn(target, value, data)` /
    `staticcallNoReturn(target, data)`: a call with no output area whose
    success flag is the only result."""
    found = _match_template(node, function, declarations,
                            "@0 := call(gas(),@1,@2,add(@3,32),mload(@3),0,0)",
                            ["bool", "address", "uint256", "bytesMemory"])
    if found is not None:
        success, target, value, data = (lean_string(x["name"]) for x in found)
        return {"idiom": "callNoOutput",
                "lean": f"AsmIdiom.callNoOutput {success} {target} (some {value}) {data}"}
    found = _match_template(node, function, declarations,
                            "@0 := staticcall(gas(),@1,add(@2,32),mload(@2),0,0)",
                            ["bool", "address", "bytesMemory"])
    if found is not None:
        success, target, data = (lean_string(x["name"]) for x in found)
        return {"idiom": "callNoOutput",
                "lean": f"AsmIdiom.callNoOutput {success} {target} none {data}"}
    return None


def match_return_data_size(node, function, declarations):
    """`LowLevelCall.returnDataSize`: `size := returndatasize()`."""
    found = _match_template(node, function, declarations, "@0 := returndatasize()", ["uint256"])
    if found is None:
        return None
    return {"idiom": "returnDataSize", "lean": f"AsmIdiom.returnDataSize {lean_string(found[0]['name'])}"}


RETURN_DATA_TEMPLATE = (
    "@0 := mload(64);mstore(@0,returndatasize());returndatacopy(add(@0,32),0,returndatasize());"
    "mstore(64,add(@0,add(32,returndatasize())))")


def match_return_data_copy(node, function, declarations):
    """`LowLevelCall.returnData`: a fresh `bytes memory` holding the
    returndata of the last call."""
    found = _match_template(node, function, declarations, RETURN_DATA_TEMPLATE, ["bytesMemory"])
    if found is None:
        return None
    return {"idiom": "returnDataCopy", "lean": f"AsmIdiom.returnDataCopy {lean_string(found[0]['name'])}"}


def match_bubble_return_data(node, function, declarations):
    """`LowLevelCall.bubbleRevert()` (revert with the last call's returndata)
    and `bubbleRevert(bytes memory returndata)` (revert with those bytes)."""
    found = _match_template(node, function, declarations,
                            "let %0 := mload(64);returndatacopy(%0,0,returndatasize());revert(%0,returndatasize())",
                            [])
    if found is not None:
        return {"idiom": "bubbleReturnData", "lean": "AsmIdiom.bubbleReturnData"}
    return None


def match_revert_bytes(node, function, declarations):
    """`LowLevelCall.bubbleRevert(bytes memory returndata)`:
    `revert(add(returndata, 0x20), mload(returndata))`, revert with exactly
    the bytes of a `bytes memory` local."""
    found = _match_template(node, function, declarations, "revert(add(@0,32),mload(@0))", ["bytesMemory"])
    if found is None:
        return None
    return {"idiom": "revertBytes", "lean": f"AsmIdiom.revertBytes {lean_string(found[0]['name'])}"}


# The closed idiom registry: name -> structural matcher. A matcher returns the
# `AssemblyIdiom` payload (its `idiom` field equal to the registry key) or None.
ASSEMBLY_IDIOMS: dict[str, Any] = {
    "storageSlotBind": match_storage_slot_bind,
    "pureYul": match_pure_yul,
    "storageSlotBindVar": match_storage_slot_bind_var,
    "panicRevert": match_panic_revert,
    "optionalReturnCall": match_optional_return_call,
    "staticcallBoolUint32": match_staticcall_bool_uint32,
    "memoryArrayRetype": match_memory_array_retype,
    "staticcallUint8": match_staticcall_uint8,
    "typedDataHash": match_typed_data_hash,
    "transientYul": match_transient_yul,
    "callNoOutput": match_call_no_output,
    "returnDataSize": match_return_data_size,
    "returnDataCopy": match_return_data_copy,
    "bubbleReturnData": match_bubble_return_data,
    "revertBytes": match_revert_bytes,
}


def asm_idiom_stmt(node: dict[str, Any]) -> str:
    """Lean surface statement of a rewritten `AssemblyIdiom` node."""
    idiom = node.get("idiom")
    if idiom == "storageSlotBind":
        target = node.get("target")
        slot = node.get("slot")
        if not isinstance(target, str) or not isinstance(slot, str) or not slot.isdigit():
            fail("malformed storageSlotBind assembly idiom")
        return f"Stmt.asmIdiom (AsmIdiom.storageSlotBind {lean_string(target)} {slot})"
    if idiom in ASSEMBLY_IDIOMS:
        term = node.get("lean")
        if not isinstance(term, str) or not (term == f"AsmIdiom.{idiom}"
                                             or term.startswith(f"AsmIdiom.{idiom} ")):
            fail(f"malformed {idiom} assembly idiom")
        return f"Stmt.asmIdiom ({term})"
    fail(f"unknown assembly idiom {idiom!r}")


def _declarations_by_id(ast: Any) -> dict[int, dict[str, Any]]:
    found: dict[int, dict[str, Any]] = {}

    def go(item: Any) -> None:
        if isinstance(item, dict):
            if item.get("nodeType") in ("VariableDeclaration", "UserDefinedValueTypeDefinition",
                                        "ContractDefinition") \
                    and isinstance(item.get("id"), int):
                found[item["id"]] = item
            for child in item.values():
                go(child)
        elif isinstance(item, list):
            for child in item:
                go(child)

    go(ast)
    return found


def apply_assembly_idioms(ast: dict[str, Any]) -> dict[str, Any]:
    """Rewrite every `InlineAssembly` node matching a registry entry into an
    `AssemblyIdiom` node (in place); unmatched blocks are left untouched."""
    declarations = _declarations_by_id(ast)

    def go(item: Any, function: dict[str, Any] | None) -> None:
        if isinstance(item, dict):
            node_type = item.get("nodeType")
            if node_type == "InlineAssembly":
                for name, matcher in ASSEMBLY_IDIOMS.items():
                    payload = matcher(item, function, declarations)
                    if payload is not None and payload.get("idiom") == name:
                        rewritten = {"nodeType": "AssemblyIdiom", "id": item.get("id"),
                                     "src": item.get("src"), **payload}
                        item.clear()
                        item.update(rewritten)
                        break
                return
            if node_type in ("FunctionDefinition", "ModifierDefinition"):
                function = item
            for child in item.values():
                go(child, function)
        elif isinstance(item, list):
            for child in item:
                go(child, function)

    go(ast, None)
    return ast


# ---------------------------------------------------------------------------
# Entry-point closure pruning (opt-in: `--prune-unreachable`, `--drop-function`)
#
# A flattened source carries every library and base it imports, most of which
# the selected contract never reaches (proxy helpers, unused library
# functions, ...). With `--prune-unreachable` the importer keeps only the
# declarations reachable from the selected contract's entry points; with
# `--drop-function NAME` (repeatable) the selected contract's public/external
# functions called NAME are removed first, so code reachable only from them
# goes too. Nothing is ever rewritten: a declaration is kept verbatim or
# removed whole, so the kept code is checked exactly as before. See
# `docs/entry-point-pruning.md`.
# ---------------------------------------------------------------------------

_CALLABLE_NODE_TYPES = ("FunctionDefinition", "ModifierDefinition")


def _index_ast(ast: dict[str, Any]) -> tuple[dict[int, dict[str, Any]], dict[int, int]]:
    """Declarations by id, and the id of the ContractDefinition enclosing each
    declaration (absent for file-level declarations)."""
    by_id: dict[int, dict[str, Any]] = {}
    owner: dict[int, int] = {}

    def go(item: Any, contract_id: int | None) -> None:
        if isinstance(item, dict):
            node_id = item.get("id")
            if isinstance(node_id, int) and "nodeType" in item:
                by_id[node_id] = item
                if contract_id is not None:
                    owner[node_id] = contract_id
            if item.get("nodeType") == "ContractDefinition" and isinstance(node_id, int):
                contract_id = node_id
            for child in item.values():
                go(child, contract_id)
        elif isinstance(item, list):
            for child in item:
                go(child, contract_id)

    go(ast, None)
    return by_id, owner


def _referenced_ids(item: Any) -> set[int]:
    """Every declaration id a node mentions: `referencedDeclaration` (identifiers,
    member accesses, identifier paths, user-defined type names) and the
    operator `function` of a user-defined operator."""
    found: set[int] = set()

    def go(node: Any) -> None:
        if isinstance(node, dict):
            ref = node.get("referencedDeclaration")
            if isinstance(ref, int):
                found.add(ref)
            if node.get("nodeType") in ("BinaryOperation", "UnaryOperation"):
                fn = node.get("function")
                if isinstance(fn, int):
                    found.add(fn)
            for child in node.values():
                go(child)
        elif isinstance(node, list):
            for child in node:
                go(child)

    go(item)
    return found


def prune_unreachable(ast: dict[str, Any], contract_name: str,
                      drop_functions: Sequence[str] = (),
                      why: dict[int, Any] | None = None) -> dict[str, Any]:
    """Remove (in place) every function and modifier, and every contract,
    library or interface, that the selected contract cannot reach.

    Roots: the selected contract's linearization `L` — every function of `L`
    that is public, external, a constructor, receive or fallback (except the
    public/external functions named in `drop_functions`), every state variable
    and base-constructor specifier of `L`, and every `using` directive.
    Closure: any declaration a kept node references; for a kept function or
    modifier of `L`, every override of it in `L` (virtual dispatch) and every
    function or modifier it overrides (so `override` still resolves); a
    referenced declaration keeps the contract that declares it. A kept
    contract outside `L` that is neither a library nor an interface is kept
    whole (its own entry points and bases), as are interfaces. Library
    functions and functions of `L` that are not reached are removed.

    `why`, when given, receives for each kept declaration id the id of the
    node that first reached it (a debugging aid)."""
    by_id, owner = _index_ast(ast)
    contract = find_contract(ast, contract_name)
    lin = [cid for cid in contract.get("linearizedBaseContracts") or [] if cid in by_id]
    lin_set = set(lin)
    drop = set(drop_functions)
    for name in drop:
        if not any(node.get("nodeType") == "FunctionDefinition" and node.get("name") == name
                   and node.get("visibility") in ("public", "external")
                   for cid in lin for node in by_id[cid].get("nodes", [])):
            fail(f"--drop-function {name!r}: no public/external function of that name in "
                 f"the linearization of {contract_name!r}")

    def is_dropped(node: dict[str, Any]) -> bool:
        return (node.get("nodeType") == "FunctionDefinition" and owner.get(node.get("id")) in lin_set
                and node.get("name") in drop and node.get("visibility") in ("public", "external")
                and node.get("implemented") is not False)

    # The declarations a dropped function implements (its `baseFunctions`
    # closure) that have no body: removed with it unless something kept
    # mentions them, so the contract does not become abstract.
    dropped_bases: set[int] = set()
    pending = [n.get("id") for n in by_id.values() if is_dropped(n)]
    while pending:
        current_id = pending.pop()
        for base in by_id.get(current_id, {}).get("baseFunctions") or []:
            if isinstance(base, int) and base not in dropped_bases:
                dropped_bases.add(base)
                pending.append(base)
    dropped_bases = {i for i in dropped_bases if by_id.get(i, {}).get("implemented") is False}

    # overrides inside L: base id -> overriding ids (transitive via repeated passes)
    overriders: dict[int, set[int]] = {}
    for cid in lin:
        for node in by_id[cid].get("nodes", []):
            if node.get("nodeType") in _CALLABLE_NODE_TYPES:
                for base in (node.get("baseFunctions") or []) + (node.get("baseModifiers") or []):
                    if isinstance(base, int):
                        overriders.setdefault(base, set()).add(node["id"])

    kept_decls: set[int] = set()
    kept_contracts: set[int] = set(lin)
    whole_contracts: set[int] = set()
    work: list[Any] = []

    current: list[Any] = [None]

    def keep_decl(decl_id: int) -> None:
        node = by_id.get(decl_id)
        if node is None or decl_id in kept_decls or is_dropped(node):
            return
        kept_decls.add(decl_id)
        if why is not None:
            why[decl_id] = current[0]
        if node.get("nodeType") == "ContractDefinition":
            keep_contract(decl_id)
            return
        work.append(node)
        cid = owner.get(decl_id)
        if cid is not None:
            keep_contract(cid)
        if node.get("nodeType") in _CALLABLE_NODE_TYPES:
            for base in (node.get("baseFunctions") or []) + (node.get("baseModifiers") or []):
                if isinstance(base, int):
                    keep_decl(base)
            for sub in overriders.get(decl_id, ()):
                keep_decl(sub)

    def keep_contract(cid: int) -> None:
        node = by_id.get(cid)
        if node is None or node.get("nodeType") != "ContractDefinition":
            return
        new = cid not in kept_contracts
        kept_contracts.add(cid)
        whole = cid not in lin_set and node.get("contractKind") != "library"
        if whole and cid not in whole_contracts:
            whole_contracts.add(cid)
            for base in node.get("linearizedBaseContracts") or []:
                if base != cid:
                    keep_contract(base)
                    if by_id.get(base, {}).get("contractKind") != "library":
                        whole_contracts.add(base)
                        for item in by_id.get(base, {}).get("nodes", []):
                            if isinstance(item.get("id"), int):
                                keep_decl(item["id"])
            for item in node.get("nodes", []):
                if isinstance(item.get("id"), int):
                    keep_decl(item["id"])
        if new:
            # Contract-level directives and base specifiers are always kept.
            for item in node.get("nodes", []):
                if item.get("nodeType") == "UsingForDirective":
                    work.append(item)
            work.extend(node.get("baseContracts") or [])

    for cid in lin:
        node = by_id[cid]
        work.extend(node.get("baseContracts") or [])
        for item in node.get("nodes", []):
            node_type = item.get("nodeType")
            if node_type == "FunctionDefinition":
                if item.get("id") in dropped_bases:
                    continue
                if (item.get("visibility") in ("public", "external")
                        or item.get("kind") in ("constructor", "receive", "fallback")):
                    keep_decl(item["id"])
            elif node_type in ("VariableDeclaration", "UsingForDirective"):
                if isinstance(item.get("id"), int):
                    keep_decl(item["id"])
    for item in ast.get("nodes", []):
        if item.get("nodeType") == "UsingForDirective":
            work.append(item)

    while work:
        node = work.pop()
        current[0] = node.get("id")
        for ref in _referenced_ids(node):
            keep_decl(ref)

    def keep_member(item: dict[str, Any], cid: int) -> bool:
        if item.get("nodeType") not in _CALLABLE_NODE_TYPES:
            return True
        if item.get("id") in dropped_bases and item.get("id") not in kept_decls:
            return False
        if cid in whole_contracts or by_id[cid].get("contractKind") == "interface":
            return True
        return item.get("id") in kept_decls

    nodes = []
    for item in ast.get("nodes", []):
        node_type = item.get("nodeType")
        if node_type == "ContractDefinition":
            if item["id"] not in kept_contracts:
                continue
            item["nodes"] = [m for m in item.get("nodes", []) if keep_member(m, item["id"])]
        elif node_type == "FunctionDefinition" and item.get("id") not in kept_decls:
            continue
        nodes.append(item)
    ast["nodes"] = nodes
    return ast


def guard_no_unsupported_nodes(ast: dict[str, Any]) -> None:
    coverage = frontend_coverage(ast)
    excluded = coverage["excluded"]
    details = []
    for node_type in sorted(excluded):
        reason = EXCLUDED_NODE_TYPES.get(
            node_type,
            "Yul AST nodes are intentionally out of scope",
        )
        details.append(f"{node_type} ({reason})")
    if details:
        fail("excluded Solidity AST nodes present: " + "; ".join(details))
    unimplemented = coverage["unimplemented"]
    if unimplemented:
        fail("unimplemented Solidity AST nodes present: " + ", ".join(sorted(unimplemented)))
    unclassified_fields = coverage["unclassifiedChildFields"]
    if unclassified_fields:
        fail("unclassified Solidity AST child fields present: " + ", ".join(sorted(unclassified_fields)))
    unclassified_scalars = coverage["unclassifiedScalarFields"]
    if unclassified_scalars:
        fail("unclassified Solidity AST scalar fields present: " + ", ".join(sorted(unclassified_scalars)))
    unknown_scalar_values = coverage["unknownSourceScalarValues"]
    if unknown_scalar_values:
        fail("unknown Solidity AST source scalar values present: " + ", ".join(sorted(unknown_scalar_values)))


def standard_json_input(path: Path) -> dict[str, Any]:
    name = source_key(path)
    return {
        "language": "Solidity",
        "sources": {name: {"content": path.read_text(encoding="utf-8")}},
        "settings": {"outputSelection": {"*": {"": ["ast"]}}},
    }


def _compile_solc_request(solc: str, request: dict[str, Any]) -> dict[str, Any]:
    completed = subprocess.run(
        [solc, "--standard-json"],
        input=json.dumps(request),
        text=True,
        stdout=subprocess.PIPE,
        stderr=subprocess.PIPE,
        check=False,
    )
    try:
        output = json.loads(completed.stdout)
    except json.JSONDecodeError as exc:
        fail(f"solc did not return JSON: {exc}\nstdout was:\n{completed.stdout}")
    diagnostics = output.get("errors", [])
    errors = [
        item.get("formattedMessage") or item.get("message") or str(item)
        for item in diagnostics
        if isinstance(item, dict)
        if item.get("severity") == "error"
    ]
    if completed.returncode != 0 or errors:
        fail("\n".join(errors) or completed.stderr or f"solc exited {completed.returncode}")
    return output


def run_solc_ast(solc: str, path: Path) -> tuple[str, dict[str, Any]]:
    request = standard_json_input(path)
    # solc may resolve imports from disk outside this single-source request.
    # Conservatively bypass caching until that dependency closure is explicit.
    has_imports = any(re.search(r"\bimport\b", src["content"])
                      for src in request["sources"].values())
    identity = None if has_imports else _CACHE.tool_identity(solc)
    output = (_CACHE.cached("solc-ast", {"tool": identity, "request": request},
                           lambda: _compile_solc_request(solc, request))
              if identity is not None else _compile_solc_request(solc, request))
    sources = output.get("sources")
    name = source_key(path)
    if not isinstance(sources, dict) or name not in sources:
        fail(f"solc output did not contain source {name!r}")
    ast = sources[name].get("ast")
    if not isinstance(ast, dict):
        fail(f"solc output for {name!r} did not contain an AST")
    # Closed inline-assembly idiom registry (docs/assembly-idioms.md): applied
    # here so the renderer, the coverage audit and the contest gate all see
    # the same tree. Unmatched `InlineAssembly` nodes are left as solc gave them.
    return name, apply_assembly_idioms(ast)


def find_contract(ast: dict[str, Any], contract_name: str) -> dict[str, Any]:
    for node in contract_definitions(ast):
        if node.get("name") == contract_name:
            return node
    fail(f"contract {contract_name!r} not found in solc AST")


def contract_definitions(ast: dict[str, Any]) -> list[dict[str, Any]]:
    contracts = []
    for node in ast.get("nodes", []):
        if not isinstance(node, dict):
            continue
        if node.get("nodeType") != "ContractDefinition":
            continue
        contracts.append(node)
    return contracts


def type_from_name(name: str) -> str:
    if name == "bool":
        return "Ty.bool"
    if name == "address":
        return "Ty.address false"
    if name == "address payable":
        return "Ty.address true"
    if name == "string":
        return "Ty.string"
    if name == "bytes":
        return "Ty.bytes"
    match = re.fullmatch("uint([0-9]*)", name)
    if match:
        bits = int(match.group(1) or "256")
        return f"Ty.uint {bits}"
    match = re.fullmatch("int([0-9]*)", name)
    if match:
        bits = int(match.group(1) or "256")
        return f"Ty.int {bits}"
    match = re.fullmatch("bytes([0-9]+)", name)
    if match:
        return f"Ty.bytesN {int(match.group(1))}"
    # Bare `fixed`/`ufixed` are aliases for the 128x18 forms (solc emits the
    # bare name on the elementary-type node even though the typeString is
    # `fixed128x18`/`ufixed128x18`).
    if name == "fixed":
        return "Ty.fixed 128 18"
    if name == "ufixed":
        return "Ty.ufixed 128 18"
    match = re.fullmatch("fixed([0-9]+)x([0-9]+)", name)
    if match:
        return f"Ty.fixed {int(match.group(1))} {int(match.group(2))}"
    match = re.fullmatch("ufixed([0-9]+)x([0-9]+)", name)
    if match:
        return f"Ty.ufixed {int(match.group(1))} {int(match.group(2))}"
    fail(f"unsupported Solidity elementary type {name!r}")


def unit_denomination(value: str) -> str:
    mapping = {
        "wei": "UnitDenomination.wei",
        "gwei": "UnitDenomination.gwei",
        "ether": "UnitDenomination.ether",
        "seconds": "UnitDenomination.seconds",
        "minutes": "UnitDenomination.minutes",
        "hours": "UnitDenomination.hours",
        "days": "UnitDenomination.days",
        "weeks": "UnitDenomination.weeks",
    }
    if value not in mapping:
        fail(f"unsupported unit denomination {value!r}")
    return mapping[value]


def literal_number_nat(node: dict[str, Any]) -> int:
    if node.get("nodeType") != "Literal" or node.get("kind") != "number":
        fail("expected numeric literal")
    value = node.get("value")
    if not isinstance(value, str) or not re.fullmatch("[0-9]+", value):
        fail("numeric literal must be a decimal natural number")
    return int(value)


def array_length_nat_from_node(node: dict[str, Any]) -> int:
    # The array node's typeString contains solc's fully folded constant.  Read
    # it before inspecting the literal spelling: for `uint[2 gwei]`, the child
    # literal still has `value: "2"` plus `subdenomination: "gwei"`, while the
    # array type is correctly reported as `uint256[2000000000]`.  The same
    # route handles scientific and fractional constant expressions uniformly.
    type_descriptions = node.get("typeDescriptions")
    type_string = None
    if isinstance(type_descriptions, dict):
        raw_type_string = type_descriptions.get("typeString")
        if isinstance(raw_type_string, str):
            type_string = raw_type_string
    if type_string is not None:
        match = re.search("\\[([0-9]+)\\]$", type_string)
        if match:
            return int(match.group(1))
    length = node.get("length")
    if isinstance(length, dict) and length.get("nodeType") == "Literal":
        try:
            return literal_number_nat(length)
        except ImportError:
            pass
    fail("ArrayTypeName length must resolve to a concrete static length")


def type_expression_length_nat_from_node(index: dict[str, Any]) -> int:
    # The index of an array *type expression* (e.g. `uint8[1e1]`) may be a
    # scientific/unit-denominated literal that isn't a bare `[0-9]+`. Mirror the
    # typeString fallback used by `array_length_nat_from_node`: read solc's
    # already-folded value off the index node's typeDescriptions.
    try:
        return literal_number_nat(index)
    except ImportError:
        pass
    type_descriptions = index.get("typeDescriptions")
    if isinstance(type_descriptions, dict):
        raw_type_string = type_descriptions.get("typeString")
        if isinstance(raw_type_string, str):
            match = re.search("int_const ([0-9]+)$", raw_type_string)
            if match:
                return int(match.group(1))
        type_identifier = type_descriptions.get("typeIdentifier")
        if isinstance(type_identifier, str):
            match = re.fullmatch("t_rational_([0-9]+)_by_1", type_identifier)
            if match:
                return int(match.group(1))
    fail("array type expression length must resolve to a concrete static length")


def is_type_expression_node(node: dict[str, Any]) -> bool:
    type_descriptions = node.get("typeDescriptions")
    if not isinstance(type_descriptions, dict):
        return False
    type_identifier = type_descriptions.get("typeIdentifier")
    return isinstance(type_identifier, str) and type_identifier.startswith("t_type$")


def type_from_node(node: dict[str, Any]) -> str:
    node_type = node.get("nodeType")
    if node_type == "ElementaryTypeName":
        name = node.get("name")
        if not isinstance(name, str):
            fail("ElementaryTypeName missing name")
        if name == "address" and node.get("stateMutability") == "payable":
            name = "address payable"
        return type_from_name(name)
    if node_type == "UserDefinedTypeName":
        path = node.get("pathNode", {}).get("name") or node.get("name")
        if not isinstance(path, str):
            fail("UserDefinedTypeName missing name")
        return f"Ty.user ({path_from_segments(path.split('.'))})"
    if node_type == "Mapping":
        key_type = node.get("keyType")
        value_type = node.get("valueType")
        if not isinstance(key_type, dict) or not isinstance(value_type, dict):
            fail("Mapping missing keyType or valueType")
        return f"Ty.mapping ({type_from_node(key_type)}) ({type_from_node(value_type)})"
    if node_type == "ArrayTypeName":
        base_type = node.get("baseType")
        if not isinstance(base_type, dict):
            fail("ArrayTypeName missing baseType")
        length = node.get("length")
        length_part = "none"
        if length is not None:
            if not isinstance(length, dict):
                fail("ArrayTypeName.length must be an object")
            length_value = array_length_nat_from_node(node)
            length_part = f"some {length_value}"
        return f"Ty.array ({type_from_node(base_type)}) ({length_part})"
    if node_type == "FunctionTypeName":
        params = node.get("parameterTypes")
        returns = node.get("returnParameterTypes")
        if not isinstance(params, dict) or not isinstance(returns, dict):
            fail("FunctionTypeName missing parameter or return type list")
        function_visibility = str(node.get("visibility", "internal"))
        return (
            "Ty.functionWithLocations "
            + parameter_type_list(params)
            + " "
            + parameter_location_list(params)
            + " "
            + parameter_type_list(returns)
            + " "
            + parameter_location_list(returns)
            + " "
            + state_mutability(str(node.get("stateMutability", "nonpayable")))
            + " "
            + visibility_value(function_visibility)
        )
    fail(f"unsupported type node {node_type!r}")


def type_from_expression_node(node: dict[str, Any]) -> str:
    node_type = node.get("nodeType")
    if node_type == "ElementaryTypeNameExpression":
        type_name = node.get("typeName")
        if not isinstance(type_name, dict):
            fail("ElementaryTypeNameExpression missing typeName")
        return type_from_node(type_name)
    if node_type == "Identifier":
        name = node.get("name")
        if not isinstance(name, str):
            fail("type Identifier missing name")
        return f"Ty.user ({path_from_name(name)})"
    if node_type == "MemberAccess":
        return f"Ty.user ({path_from_segments(node_path_segments(node))})"
    if node_type == "IndexAccess" and is_type_expression_node(node):
        base = node.get("baseExpression")
        index = node.get("indexExpression")
        if not isinstance(base, dict):
            fail("array type expression missing baseExpression")
        length_part = "none"
        if index is not None:
            if not isinstance(index, dict):
                fail("array type expression index must be an object")
            length_part = f"some {type_expression_length_nat_from_node(index)}"
        return "Ty.array (" + type_from_expression_node(base) + ") (" + length_part + ")"
    fail(f"unsupported type expression node {node_type!r}")


def is_payable_address_type_node(node: Any) -> bool:
    return (
        isinstance(node, dict)
        and node.get("nodeType") == "ElementaryTypeName"
        and node.get("name") == "address"
        and node.get("stateMutability") == "payable"
    )


def parameter_from_node(node: dict[str, Any]) -> str:
    if node.get("nodeType") != "VariableDeclaration":
        fail("expected VariableDeclaration parameter")
    type_name = node.get("typeName")
    if not isinstance(type_name, dict):
        fail("parameter missing typeName")
    name = node.get("name")
    name_part = lean_option(lean_string(name)) if isinstance(name, str) and name else "none"
    location = node.get("storageLocation")
    location_part = "none"
    if location == "memory":
        location_part = "some DataLocation.memory"
    elif location == "calldata":
        location_part = "some DataLocation.calldata"
    elif location == "storage":
        location_part = "some DataLocation.storage"
    return (
        "{ name := "
        + name_part
        + ", ty := "
        + type_from_node(type_name)
        + ", location := "
        + location_part
        + " }"
    )


def var_binding_from_node(node: Any) -> str:
    if node is None:
        return "{ name := none, ty := none, location := none }"
    if not isinstance(node, dict):
        fail("unsupported tuple-style variable declaration")
    return parameter_from_node(node)


def parameter_list(node: dict[str, Any]) -> str:
    if node.get("nodeType") != "ParameterList":
        fail("expected ParameterList")
    params = node.get("parameters", [])
    if not isinstance(params, list):
        fail("ParameterList.parameters must be a list")
    return lean_list([parameter_from_node(param) for param in params])


def parameter_type_list(node: dict[str, Any]) -> str:
    if node.get("nodeType") != "ParameterList":
        fail("expected ParameterList")
    params = node.get("parameters", [])
    if not isinstance(params, list):
        fail("ParameterList.parameters must be a list")
    types = []
    for param in params:
        if not isinstance(param, dict) or param.get("nodeType") != "VariableDeclaration":
            fail("function type parameter must be a VariableDeclaration")
        type_name = param.get("typeName")
        if not isinstance(type_name, dict):
            fail("function type parameter missing typeName")
        types.append(type_from_node(type_name))
    return lean_list(types)


def parameter_location_list(node: dict[str, Any]) -> str:
    if node.get("nodeType") != "ParameterList":
        fail("expected ParameterList")
    params = node.get("parameters", [])
    if not isinstance(params, list):
        fail("ParameterList.parameters must be a list")
    locations = []
    for param in params:
        if not isinstance(param, dict) or param.get("nodeType") != "VariableDeclaration":
            fail("function type parameter must be a VariableDeclaration")
        location = param.get("storageLocation")
        if location in (None, "default"):
            locations.append("none")
        elif location == "memory":
            locations.append("some DataLocation.memory")
        elif location == "calldata":
            locations.append("some DataLocation.calldata")
        elif location == "storage":
            locations.append("some DataLocation.storage")
        else:
            fail(f"unsupported function type data location {location!r}")
    return lean_list(locations)


def visibility(value: str) -> str:
    mapping = {
        "public": "some Visibility.public_",
        "private": "some Visibility.private_",
        "internal": "some Visibility.internal_",
        "external": "some Visibility.external_",
        "default": "none",
    }
    if value not in mapping:
        fail(f"unsupported visibility {value!r}")
    return mapping[value]


def visibility_value(value: str) -> str:
    mapping = {
        "public": "Visibility.public_",
        "private": "Visibility.private_",
        "internal": "Visibility.internal_",
        "external": "Visibility.external_",
    }
    if value not in mapping:
        fail(f"unsupported visibility {value!r}")
    return mapping[value]


def state_mutability(value: str) -> str:
    mapping = {
        "pure": "StateMutability.pure",
        "view": "StateMutability.view",
        "nonpayable": "StateMutability.nonpayable",
        "payable": "StateMutability.payable",
    }
    if value not in mapping:
        fail(f"unsupported state mutability {value!r}")
    return mapping[value]


def function_kind(value: str) -> str:
    mapping = {
        "function": "FunctionKind.function",
        "freeFunction": "FunctionKind.function",
        "constructor": "FunctionKind.constructor",
        "receive": "FunctionKind.receive",
        "fallback": "FunctionKind.fallback",
    }
    if value not in mapping:
        fail(f"unsupported function kind {value!r}")
    return mapping[value]


def override_specifier_from_node(node: Any) -> str:
    if node is None:
        return "none"
    if not isinstance(node, dict) or node.get("nodeType") != "OverrideSpecifier":
        fail("override specifier must be an OverrideSpecifier")
    overrides = node.get("overrides", [])
    if not isinstance(overrides, list):
        fail("OverrideSpecifier.overrides must be a list")
    if not all(isinstance(override, dict) for override in overrides):
        fail("OverrideSpecifier.overrides entries must be nodes")
    return "some { bases := " + lean_list([path_from_node(override) for override in overrides]) + " }"


def var_mutability(value: str) -> str:
    mapping = {
        "mutable": "VarMutability.mutable",
        "constant": "VarMutability.constant",
        "immutable": "VarMutability.immutable",
        "transient": "VarMutability.transient",
    }
    if value not in mapping:
        fail(f"unsupported variable mutability {value!r}")
    return mapping[value]


def binary_op(op: str) -> str:
    mapping = {
        "+": "BinaryOp.add",
        "-": "BinaryOp.sub",
        "*": "BinaryOp.mul",
        "/": "BinaryOp.div",
        "%": "BinaryOp.mod",
        "**": "BinaryOp.exp",
        "==": "BinaryOp.eq",
        "!=": "BinaryOp.ne",
        "<": "BinaryOp.lt",
        ">": "BinaryOp.gt",
        "<=": "BinaryOp.le",
        ">=": "BinaryOp.ge",
        "&&": "BinaryOp.boolAnd",
        "||": "BinaryOp.boolOr",
        "&": "BinaryOp.bitAnd",
        "|": "BinaryOp.bitOr",
        "^": "BinaryOp.bitXor",
        "<<": "BinaryOp.shl",
        ">>": "BinaryOp.shr",
    }
    if op not in mapping:
        fail(f"unsupported binary operator {op!r}")
    return mapping[op]


def using_operator(op: str, param_count: int | None = None) -> str:
    binary_mapping = {
        "+": "BinaryOp.add",
        "-": "BinaryOp.sub",
        "*": "BinaryOp.mul",
        "/": "BinaryOp.div",
        "%": "BinaryOp.mod",
        "**": "BinaryOp.exp",
        "==": "BinaryOp.eq",
        "!=": "BinaryOp.ne",
        "<": "BinaryOp.lt",
        ">": "BinaryOp.gt",
        "<=": "BinaryOp.le",
        ">=": "BinaryOp.ge",
        "&": "BinaryOp.bitAnd",
        "|": "BinaryOp.bitOr",
        "^": "BinaryOp.bitXor",
    }
    if op == "~":
        return "some (UsingOperator.unary UnaryOp.bitNot)"
    if op == "-" and param_count == 1:
        return "some (UsingOperator.unary UnaryOp.neg)"
    if op in binary_mapping:
        return f"some (UsingOperator.binary {binary_mapping[op]})"
    fail(f"unsupported using operator {op!r}")


def assign_op(op: str) -> str:
    mapping = {
        "=": "AssignOp.assign",
        "+=": "AssignOp.addAssign",
        "-=": "AssignOp.subAssign",
        "*=": "AssignOp.mulAssign",
        "/=": "AssignOp.divAssign",
        "%=": "AssignOp.modAssign",
        "&=": "AssignOp.bitAndAssign",
        "|=": "AssignOp.bitOrAssign",
        "^=": "AssignOp.bitXorAssign",
        "<<=": "AssignOp.shlAssign",
        ">>=": "AssignOp.shrAssign",
    }
    if op not in mapping:
        fail(f"unsupported assignment operator {op!r}")
    return mapping[op]


def unary_op(op: str, prefix: Any) -> str:
    mapping = {
        "!": "UnaryOp.logicalNot",
        "~": "UnaryOp.bitNot",
        "-": "UnaryOp.neg",
        "delete": "UnaryOp.delete",
    }
    if op == "++":
        if prefix is True:
            return "UnaryOp.preIncrement"
        return "UnaryOp.postIncrement"
    if op == "--":
        if prefix is True:
            return "UnaryOp.preDecrement"
        return "UnaryOp.postDecrement"
    if op not in mapping:
        fail(f"unsupported unary operator {op!r}")
    return mapping[op]


def args_from_nodes(args: list[Any], names: Any = None) -> str:
    if names is None or names == []:
        return lean_list([f"Arg.positional ({expr_from_node(arg)})" for arg in args])
    if not isinstance(names, list):
        fail("FunctionCall.names must be a list when present")
    if len(names) != len(args) or not all(isinstance(name, str) for name in names):
        fail("FunctionCall.names must match arguments")
    return lean_list([
        f"Arg.named {lean_string(name)} ({expr_from_node(arg)})"
        for name, arg in zip(names, args)
    ])


def call_options_from_nodes(options: list[Any], names: Any) -> str:
    if not isinstance(names, list):
        fail("FunctionCallOptions.names must be a list")
    if len(names) != len(options) or not all(isinstance(name, str) for name in names):
        fail("FunctionCallOptions.names must match options")
    return lean_list([
        f"CallOption.named {lean_string(name)} ({expr_from_node(option)})"
        for name, option in zip(names, options)
    ])


def tuple_item_from_node(node: Any) -> str:
    if node is None:
        return "TupleItem.hole"
    if not isinstance(node, dict):
        fail("unsupported tuple expression component")
    return f"TupleItem.value ({expr_from_node(node)})"


def is_abi_decode_call(expression: Any) -> bool:
    """True for the callee of an `abi.decode(...)` call."""
    if not isinstance(expression, dict):
        return False
    if expression.get("nodeType") != "MemberAccess":
        return False
    if expression.get("memberName") != "decode":
        return False
    inner = expression.get("expression")
    return (
        isinstance(inner, dict)
        and inner.get("nodeType") == "Identifier"
        and inner.get("name") == "abi"
    )


def abi_decode_type_arg_from_node(node: Any) -> str:
    """Lower `abi.decode`'s type argument, preserving a single-element tuple
    wrapper that the generic TupleExpression handling would otherwise collapse.
    solc requires this argument to be a tuple of types, so `(uint)` must stay a
    one-element `Expr.tuple` rather than degrade to a bare `Expr.typeName`."""
    if isinstance(node, dict) and node.get("nodeType") == "TupleExpression" and node.get("isInlineArray") is not True:
        components = node.get("components", [])
        if not isinstance(components, list):
            fail("TupleExpression.components must be a list")
        return "Expr.tuple " + lean_list(
            [tuple_item_from_node(component) for component in components]
        )
    return expr_from_node(node)


def try_clause_params_from_node(node: dict[str, Any]) -> str:
    params = node.get("parameters")
    if params is None:
        return "[]"
    if not isinstance(params, dict):
        fail("TryCatchClause.parameters must be a parameter list")
    return parameter_list(params)


def try_clause_body_from_node(node: dict[str, Any]) -> str:
    block = node.get("block")
    if not isinstance(block, dict):
        fail("TryCatchClause missing block")
    return stmt_from_node(block)


def catch_clause_from_node(node: dict[str, Any]) -> str:
    if node.get("nodeType") != "TryCatchClause":
        fail("expected TryCatchClause")
    error_name = node.get("errorName", "")
    if not isinstance(error_name, str):
        fail("TryCatchClause.errorName must be a string")
    name_part = "none" if error_name == "" else f"(some {lean_string(error_name)})"
    return (
        "CatchClause.clause "
        + name_part
        + " "
        + try_clause_params_from_node(node)
        + " ("
        + try_clause_body_from_node(node)
        + ")"
    )


def expr_from_node(node: dict[str, Any]) -> str:
    node_type = node.get("nodeType")
    if node_type == "Identifier":
        name = node.get("name")
        if not isinstance(name, str):
            fail("Identifier missing name")
        if name == "super":
            return f"Expr.ident {lean_string(name)}"
        if is_type_expression_node(node):
            return f"Expr.typeName (Ty.user ({path_from_name(name)}))"
        return f"Expr.ident {lean_string(name)}"
    if node_type == "Literal":
        kind = node.get("kind")
        if kind == "number":
            value = node.get("value")
            if not isinstance(value, str):
                fail("number literal missing value")
            type_descriptions = node.get("typeDescriptions")
            type_identifier = None
            if isinstance(type_descriptions, dict):
                type_identifier = type_descriptions.get("typeIdentifier")
            if type_identifier == "t_address":
                try:
                    address = int(value, 16)
                except ValueError:
                    fail(f"address literal has invalid value {value!r}")
                return f"Expr.literal (Literal.address {address})"
            subdenomination = node.get("subdenomination")
            if isinstance(subdenomination, str) and subdenomination:
                return (
                    "Expr.literal (Literal.unitNumber "
                    + lean_string(value)
                    + " "
                    + unit_denomination(subdenomination)
                    + ")"
                )
            return f"Expr.literal (Literal.number {lean_string(value)})"
        if kind == "bool":
            value = node.get("value")
            if value not in ("true", "false"):
                fail("bool literal has unexpected value")
            return f"Expr.literal (Literal.bool {'true' if value == 'true' else 'false'})"
        if kind == "string":
            value = node.get("value")
            if not isinstance(value, str):
                # solc omits `value` for a plain string literal whose bytes are
                # not valid UTF-8 (e.g. "\xff\x00\x41"); it keeps only `hexValue`
                # and gives the literal the type `literal_string hex"..."` — the
                # SAME type as a `hex"..."` literal. Such a literal converts to
                # `bytes` (accepted) but NOT to `string` (rejected: invalid UTF-8).
                # Lower it exactly like the hexString branch so the Lean type
                # (Ty.bytes) reproduces solc's accept/reject boundary; a non-UTF-8
                # byte sequence cannot be a Lean String anyway.
                hex_value = node.get("hexValue")
                if isinstance(hex_value, str):
                    return f"Expr.literal (Literal.hexString {lean_string(hex_value)})"
                fail("string literal missing value")
            return f"Expr.literal (Literal.string {lean_string(value)})"
        if kind == "hexString":
            value = node.get("hexValue")
            if not isinstance(value, str):
                fail("hex string literal missing hexValue")
            return f"Expr.literal (Literal.hexString {lean_string(value)})"
        if kind == "unicodeString":
            value = node.get("value")
            if not isinstance(value, str):
                fail("unicode string literal missing value")
            return f"Expr.literal (Literal.unicodeString {lean_string(value)})"
        fail(f"unsupported literal kind {kind!r}")
    if node_type == "ElementaryTypeNameExpression":
        type_name = node.get("typeName")
        if not isinstance(type_name, dict):
            fail("ElementaryTypeNameExpression missing typeName")
        return f"Expr.typeName ({type_from_node(type_name)})"
    if node_type == "TupleExpression":
        components = node.get("components", [])
        if not isinstance(components, list):
            fail("TupleExpression.components must be a list")
        if node.get("isInlineArray") is True:
            if any(component is None for component in components):
                fail("inline array expression cannot contain tuple holes")
            return "Expr.array " + lean_list([expr_from_node(component) for component in components])
        if len(components) == 1 and isinstance(components[0], dict):
            return expr_from_node(components[0])
        return "Expr.tuple " + lean_list([tuple_item_from_node(component) for component in components])
    if node_type == "UnaryOperation":
        sub_expression = node.get("subExpression")
        op = node.get("operator")
        if not isinstance(sub_expression, dict) or not isinstance(op, str):
            fail("UnaryOperation missing subExpression or operator")
        operator_function = user_defined_operator_name(node)
        if operator_function is not None:
            # solc bound this operator symbol to a free function via
            # `using {f as -} for T`; it resolves `-a` to a call `f(a)` that
            # runs with its own checked/unchecked context. Lower to that call so
            # the internal-call boundary executes the operator body, not the
            # built-in operator on the underlying word.
            return (
                "Expr.call (Expr.ident "
                + lean_string(operator_function)
                + ") "
                + args_from_nodes([sub_expression])
            )
        return (
            "Expr.unary "
            + unary_op(op, node.get("prefix"))
            + " ("
            + expr_from_node(sub_expression)
            + ")"
        )
    if node_type == "FunctionCall":
        expression = node.get("expression")
        args = node.get("arguments", [])
        if not isinstance(expression, dict) or not isinstance(args, list):
            fail("FunctionCall missing expression or arguments")
        # solc parses a parenthesized callee (`((new bytes))(4)`, `(f)(x)`) with
        # the call target wrapped in single-element TupleExpression grouping
        # nodes. Solidity has no 1-tuples, so those parentheses are pure grouping
        # — peel them off before dispatching on the callee's node type. Without
        # this, a parenthesized `new T` (NewExpression) misses the newExpr branch
        # below and falls through to the generic `Expr.call`, where the tuple
        # collapse re-exposes a bare NewExpression that is unsupported as an
        # ordinary expression (import fail-closed on a program solc accepts).
        while (
            expression.get("nodeType") == "TupleExpression"
            and expression.get("isInlineArray") is not True
            and isinstance(expression.get("components"), list)
            and len(expression["components"]) == 1
            and isinstance(expression["components"][0], dict)
        ):
            expression = expression["components"][0]
        if (
            node.get("kind") == "typeConversion"
            and expression.get("nodeType") == "ElementaryTypeNameExpression"
            and is_payable_address_type_node(expression.get("typeName"))
        ):
            if len(args) != 1:
                fail("payable(...) conversion must have one argument")
            if node.get("names") not in (None, []):
                fail("payable(...) conversion cannot have named arguments")
            return "Expr.payableConversion (" + expr_from_node(args[0]) + ")"
        if expression.get("nodeType") == "FunctionCallOptions":
            option_target = expression.get("expression")
            options = expression.get("options", [])
            if not isinstance(option_target, dict) or not isinstance(options, list):
                fail("FunctionCallOptions missing expression or options")
            if option_target.get("nodeType") == "NewExpression":
                type_name = option_target.get("typeName")
                if not isinstance(type_name, dict):
                    fail("NewExpression missing typeName")
                target = f"Expr.newExpr ({type_from_node(type_name)}) []"
            else:
                target = expr_from_node(option_target)
            return (
                "Expr.callWithOptions ("
                + target
                + ") "
                + call_options_from_nodes(options, expression.get("names"))
                + " "
                + args_from_nodes(args, node.get("names"))
            )
        if expression.get("nodeType") == "NewExpression":
            type_name = expression.get("typeName")
            if not isinstance(type_name, dict):
                fail("NewExpression missing typeName")
            return (
                "Expr.newExpr ("
                + type_from_node(type_name)
                + ") "
                + args_from_nodes(args, node.get("names"))
            )
        if expression.get("nodeType") == "Identifier" and expression.get("name") == "type":
            if len(args) != 1:
                fail("type(...) call must have one argument")
            return expr_from_node(args[0])
        # abi.decode's second argument is a TUPLE of types. solc's generic
        # single-element `(uint)` collapse (below, in expr_from_node) would strip
        # the tuple wrapper and make `(uint)` indistinguishable from a bare
        # `uint` — but solc accepts `(uint)` and rejects bare `uint` (error
        # 6444). Preserve the tuple wrapper here so the model can tell them
        # apart. (solc emits no AST for the rejected bare form, so only the
        # accepted parenthesized shape ever reaches the importer.)
        if (
            is_abi_decode_call(expression)
            and len(args) == 2
            and node.get("names") in (None, [])
        ):
            return (
                "Expr.call ("
                + expr_from_node(expression)
                + ") "
                + lean_list([
                    f"Arg.positional ({expr_from_node(args[0])})",
                    f"Arg.positional ({abi_decode_type_arg_from_node(args[1])})",
                ])
            )
        return "Expr.call (" + expr_from_node(expression) + ") " + args_from_nodes(args, node.get("names"))
    if node_type == "MemberAccess":
        expression = node.get("expression")
        member = node.get("memberName")
        if not isinstance(expression, dict) or not isinstance(member, str):
            fail("MemberAccess missing expression or memberName")
        # A member access whose OWN type is itself a type (`t_type$...`) is a
        # nested type-name reference — e.g. `Base.E` where enum `E` is declared
        # in contract `Base`. solc's parser keeps it as a MemberAccess, but the
        # model represents a qualified type name as a single `Ty.user` path.
        # Collapse it to `Expr.typeName (Ty.user {Base, E})` so that a further
        # member (`Base.E.Variant`) matches the same `member (typeName path) …`
        # shape used by the unqualified enum-value form.
        if is_type_expression_node(node):
            return "Expr.typeName (" + type_from_expression_node(node) + ")"
        return f"Expr.member ({expr_from_node(expression)}) {lean_string(member)}"
    if node_type == "IndexAccess":
        base = node.get("baseExpression")
        index = node.get("indexExpression")
        if is_type_expression_node(node):
            return "Expr.typeName (" + type_from_expression_node(node) + ")"
        if not isinstance(base, dict) or not isinstance(index, dict):
            fail("IndexAccess missing baseExpression or indexExpression")
        return f"Expr.index ({expr_from_node(base)}) ({expr_from_node(index)})"
    if node_type == "IndexRangeAccess":
        base = node.get("baseExpression")
        start = node.get("startExpression")
        end = node.get("endExpression")
        if not isinstance(base, dict):
            fail("IndexRangeAccess missing baseExpression")
        if start is not None and not isinstance(start, dict):
            fail("IndexRangeAccess.startExpression must be an object")
        if end is not None and not isinstance(end, dict):
            fail("IndexRangeAccess.endExpression must be an object")
        start_part = "none" if start is None else f"(some ({expr_from_node(start)}))"
        end_part = "none" if end is None else f"(some ({expr_from_node(end)}))"
        return "Expr.slice (" + expr_from_node(base) + ") " + start_part + " " + end_part
    if node_type == "BinaryOperation":
        left = node.get("leftExpression")
        right = node.get("rightExpression")
        op = node.get("operator")
        if not isinstance(left, dict) or not isinstance(right, dict) or not isinstance(op, str):
            fail("BinaryOperation missing left/right/operator")
        operator_function = user_defined_operator_name(node)
        if operator_function is not None:
            # solc bound this operator symbol to a free function via
            # `using {f as +} for T`; it resolves `a + b` to a call `f(a, b)`
            # that runs with its own checked/unchecked context (comparison
            # operators return `bool`). Lower to that call so the internal-call
            # boundary executes the operator body, not the built-in operator on
            # the underlying words.
            return (
                "Expr.call (Expr.ident "
                + lean_string(operator_function)
                + ") "
                + args_from_nodes([left, right])
            )
        return (
            "Expr.binary "
            + binary_op(op)
            + " ("
            + expr_from_node(left)
            + ") ("
            + expr_from_node(right)
            + ")"
        )
    if node_type == "Conditional":
        condition = node.get("condition")
        true_expr = node.get("trueExpression")
        false_expr = node.get("falseExpression")
        if not isinstance(condition, dict) or not isinstance(true_expr, dict) or not isinstance(false_expr, dict):
            fail("Conditional missing condition/trueExpression/falseExpression")
        return (
            "Expr.ternary ("
            + expr_from_node(condition)
            + ") ("
            + expr_from_node(true_expr)
            + ") ("
            + expr_from_node(false_expr)
            + ")"
        )
    if node_type == "Assignment":
        left = node.get("leftHandSide")
        right = node.get("rightHandSide")
        op = node.get("operator")
        if not isinstance(left, dict) or not isinstance(right, dict) or not isinstance(op, str):
            fail("Assignment missing left/right/operator")
        return (
            "Expr.assign ("
            + expr_from_node(left)
            + ") "
            + assign_op(op)
            + " ("
            + expr_from_node(right)
            + ")"
        )
    fail(f"unsupported expression node {node_type!r}")


def stmt_from_node(node: dict[str, Any]) -> str:
    node_type = node.get("nodeType")
    if node_type == "Block":
        statements = node.get("statements", [])
        if not isinstance(statements, list):
            fail("Block.statements must be a list")
        return f"Stmt.block {lean_list([stmt_from_node(stmt) for stmt in statements])}"
    if node_type == "Return":
        expression = node.get("expression")
        if expression is None:
            return "Stmt.returnValues none"
        if not isinstance(expression, dict):
            fail("Return.expression must be an object")
        return f"Stmt.returnValues (some ({expr_from_node(expression)}))"
    if node_type == "ExpressionStatement":
        expression = node.get("expression")
        if not isinstance(expression, dict):
            fail("ExpressionStatement missing expression")
        return f"Stmt.expr ({expr_from_node(expression)})"
    if node_type == "VariableDeclarationStatement":
        declarations = node.get("declarations", [])
        if not isinstance(declarations, list):
            fail("VariableDeclarationStatement.declarations must be a list")
        bindings = [var_binding_from_node(declaration) for declaration in declarations]
        initial = node.get("initialValue")
        init_part = "none"
        if initial is not None:
            if not isinstance(initial, dict):
                fail("VariableDeclarationStatement.initialValue must be an object")
            init_part = f"(some ({expr_from_node(initial)}))"
        return f"Stmt.varDecl {lean_list(bindings)} {init_part}"
    if node_type == "IfStatement":
        condition = node.get("condition")
        true_body = node.get("trueBody")
        false_body = node.get("falseBody")
        if not isinstance(condition, dict) or not isinstance(true_body, dict):
            fail("IfStatement missing condition or trueBody")
        false_part = "none"
        if false_body is not None:
            if not isinstance(false_body, dict):
                fail("IfStatement.falseBody must be an object")
            false_part = f"(some ({stmt_from_node(false_body)}))"
        return "Stmt.ifElse (" + expr_from_node(condition) + ") (" + stmt_from_node(true_body) + ") " + false_part
    if node_type == "WhileStatement":
        condition = node.get("condition")
        body = node.get("body")
        if not isinstance(condition, dict) or not isinstance(body, dict):
            fail("WhileStatement missing condition or body")
        return "Stmt.whileLoop (" + expr_from_node(condition) + ") (" + stmt_from_node(body) + ")"
    if node_type == "DoWhileStatement":
        condition = node.get("condition")
        body = node.get("body")
        if not isinstance(condition, dict) or not isinstance(body, dict):
            fail("DoWhileStatement missing condition or body")
        return "Stmt.doWhile (" + stmt_from_node(body) + ") (" + expr_from_node(condition) + ")"
    if node_type == "ForStatement":
        body = node.get("body")
        if not isinstance(body, dict):
            fail("ForStatement missing body")
        init = node.get("initializationExpression")
        condition = node.get("condition")
        loop_expression = node.get("loopExpression")
        init_part = "none"
        if init is not None:
            if not isinstance(init, dict):
                fail("ForStatement.initializationExpression must be an object")
            init_part = f"(some ({stmt_from_node(init)}))"
        cond_part = "none"
        if condition is not None:
            if not isinstance(condition, dict):
                fail("ForStatement.condition must be an object")
            cond_part = f"(some ({expr_from_node(condition)}))"
        post_part = "none"
        if loop_expression is not None:
            if not isinstance(loop_expression, dict):
                fail("ForStatement.loopExpression must be an object")
            post_expr = loop_expression
            if loop_expression.get("nodeType") == "ExpressionStatement":
                expression = loop_expression.get("expression")
                if not isinstance(expression, dict):
                    fail("ForStatement.loopExpression missing expression")
                post_expr = expression
            post_part = f"(some ({expr_from_node(post_expr)}))"
        return (
            "Stmt.forLoop "
            + init_part
            + " "
            + cond_part
            + " "
            + post_part
            + " ("
            + stmt_from_node(body)
            + ")"
        )
    if node_type == "TryStatement":
        external_call = node.get("externalCall")
        clauses = node.get("clauses", [])
        if not isinstance(external_call, dict):
            fail("TryStatement missing externalCall")
        if not isinstance(clauses, list) or not clauses:
            fail("TryStatement requires a success clause")
        success = clauses[0]
        if not isinstance(success, dict) or success.get("nodeType") != "TryCatchClause":
            fail("TryStatement success clause must be a TryCatchClause")
        if success.get("errorName", "") != "":
            fail("TryStatement success clause must not have an error name")
        catch_clauses = clauses[1:]
        if not all(
            isinstance(clause, dict) and clause.get("nodeType") == "TryCatchClause"
            for clause in catch_clauses
        ):
            fail("TryStatement catch clauses must be TryCatchClause nodes")
        return (
            "Stmt.tryCatchReturns ("
            + expr_from_node(external_call)
            + ") "
            + try_clause_params_from_node(success)
            + " ("
            + try_clause_body_from_node(success)
            + ") "
            + lean_list([catch_clause_from_node(clause) for clause in catch_clauses])
        )
    if node_type == "UncheckedBlock":
        statements = node.get("statements", [])
        if not isinstance(statements, list):
            fail("UncheckedBlock.statements must be a list")
        return f"Stmt.unchecked (Stmt.block {lean_list([stmt_from_node(stmt) for stmt in statements])})"
    if node_type == "EmitStatement":
        event_call = node.get("eventCall")
        if not isinstance(event_call, dict):
            fail("EmitStatement missing eventCall")
        return f"Stmt.emitEvent ({expr_from_node(event_call)})"
    if node_type == "RevertStatement":
        error_call = node.get("errorCall")
        if not isinstance(error_call, dict):
            fail("RevertStatement missing errorCall")
        return f"Stmt.revertCall ({expr_from_node(error_call)})"
    if node_type == "Break":
        return "Stmt.break"
    if node_type == "Continue":
        return "Stmt.continue"
    if node_type == "PlaceholderStatement":
        return "Stmt.modifierPlaceholder"
    if node_type == "AssemblyIdiom":
        return asm_idiom_stmt(node)
    fail(f"unsupported statement node {node_type!r}")


def modifier_invocation_from_node(node: dict[str, Any]) -> str:
    if node.get("nodeType") != "ModifierInvocation":
        fail("expected ModifierInvocation")
    modifier_name = node.get("modifierName")
    raw_args = node.get("arguments", None)
    if not isinstance(modifier_name, dict):
        fail("ModifierInvocation missing modifierName")
    # solc emits `arguments: null` for a bare modifier-style name (no `()`) and
    # `arguments: []` for empty parens. Preserve that distinction so the
    # typechecker can reject a bare modifier-style base-constructor call (1563).
    has_arg_list = isinstance(raw_args, list)
    if raw_args is not None and not has_arg_list:
        fail("ModifierInvocation.arguments must be a list")
    args = raw_args if has_arg_list else []
    return (
        "{ target := "
        + path_from_node(modifier_name)
        + ", args := "
        + args_from_nodes(args, node.get("names"))
        + ", hasArgList := "
        + ("true" if has_arg_list else "false")
        + " }"
    )


def function_decl_from_node(node: dict[str, Any], force_visibility_none: bool = False) -> str:
    if node.get("nodeType") != "FunctionDefinition":
        fail("expected FunctionDefinition")
    kind = str(node.get("kind", "function"))
    kind_part = function_kind(kind)
    name = node.get("name")
    if kind in ("constructor", "receive", "fallback"):
        name_part = "none"
        name_for_errors = kind
    else:
        if not isinstance(name, str):
            fail("FunctionDefinition missing name")
        name_part = "some " + lean_string(name)
        name_for_errors = name
    params = node.get("parameters")
    returns = node.get("returnParameters")
    body = node.get("body")
    if not isinstance(params, dict) or not isinstance(returns, dict):
        fail(f"function {name_for_errors} missing parameter lists")
    modifiers = node.get("modifiers", [])
    if not isinstance(modifiers, list):
        fail(f"function {name_for_errors} modifiers must be a list")
    body_part = "none"
    if body is not None:
        if not isinstance(body, dict):
            fail(f"function {name_for_errors} body must be an object")
        body_part = f"some ({stmt_from_node(body)})"
    visibility_part = "none" if force_visibility_none else visibility(str(node.get("visibility", "default")))
    return (
        "{ kind := "
        + kind_part
        + ",\n"
        + "    name := "
        + name_part
        + ",\n"
        + "    visibility := "
        + visibility_part
        + ",\n"
        + "    mutability := "
        + state_mutability(str(node.get("stateMutability", "nonpayable")))
        + ",\n"
        + "    params := "
        + parameter_list(params)
        + ",\n"
        + "    returns := "
        + parameter_list(returns)
        + ",\n"
        + "    virtual := "
        + ("true" if node.get("virtual") else "false")
        + ",\n"
        + "    override? := "
        + override_specifier_from_node(node.get("overrides"))
        + ",\n"
        + "    modifiers := "
        + lean_list([modifier_invocation_from_node(modifier) for modifier in modifiers])
        + ",\n"
        + "    body := "
        + body_part
        + " }"
    )


def function_from_node(node: dict[str, Any]) -> str | None:
    if node.get("nodeType") != "FunctionDefinition":
        return None
    return "(ContractItem.function\n  " + function_decl_from_node(node) + ")"


def modifier_from_node(node: dict[str, Any]) -> str | None:
    if node.get("nodeType") != "ModifierDefinition":
        return None
    name = node.get("name")
    params = node.get("parameters")
    body = node.get("body")
    if not isinstance(name, str) or not isinstance(params, dict):
        fail("ModifierDefinition missing name or parameters")
    body_part = "none"
    if body is not None:
        if not isinstance(body, dict):
            fail("ModifierDefinition body must be an object")
        body_part = f"some ({stmt_from_node(body)})"
    return (
        "ContractItem.modifierDecl\n  { name := "
        + lean_string(name)
        + "\n"
        + "    params := "
        + parameter_list(params)
        + "\n"
        + "    virtual := "
        + ("true" if node.get("virtual") else "false")
        + "\n"
        + "    override? := "
        + override_specifier_from_node(node.get("overrides"))
        + "\n"
        + "    body := "
        + body_part
        + " }"
    )


def state_var_decl_from_variable_node(node: dict[str, Any], initial: Any = None, force_visibility_none: bool = False) -> str:
    if node.get("nodeType") != "VariableDeclaration":
        fail("expected VariableDeclaration")
    name = node.get("name")
    type_name = node.get("typeName")
    if not isinstance(name, str) or not name or not isinstance(type_name, dict):
        fail("variable declaration missing name or typeName")
    if initial is None:
        initial = node.get("value") or node.get("initialValue")
    init_part = "none"
    if initial is not None:
        if not isinstance(initial, dict):
            fail("variable initializer must be an object")
        init_part = f"some ({expr_from_node(initial)})"
    visibility_part = "none" if force_visibility_none else visibility(str(node.get("visibility", "default")))
    mutability = str(node.get("mutability", "mutable"))
    if mutability == "mutable" and node.get("storageLocation") == "transient":
        mutability = "transient"
    return (
        "{ name := "
        + lean_string(name)
        + ",\n"
        + "    ty := "
        + type_from_node(type_name)
        + ",\n"
        + "    visibility := "
        + visibility_part
        + ",\n"
        + "    mutability := "
        + var_mutability(mutability)
        + ",\n"
        + "    override? := "
        + override_specifier_from_node(node.get("overrides"))
        + ",\n"
        + "    init := "
        + init_part
        + " }"
    )


def state_var_from_node(node: dict[str, Any]) -> list[str]:
    if node.get("nodeType") == "VariableDeclaration" and node.get("stateVariable") is True:
        return ["(ContractItem.stateVar\n  " + state_var_decl_from_variable_node(node) + ")"]
    if node.get("nodeType") != "StateVariableDeclaration":
        return []
    declarations = node.get("declarations", [])
    if not isinstance(declarations, list):
        fail("StateVariableDeclaration.declarations must be a list")
    initial = node.get("initialValue")
    init_part = "none"
    if initial is not None:
        if not isinstance(initial, dict):
            fail("state variable initialValue must be an object")
        init_part = f"some ({expr_from_node(initial)})"
    rendered = []
    for decl in declarations:
        if not isinstance(decl, dict) or decl.get("nodeType") != "VariableDeclaration":
            fail("state variable declaration must contain VariableDeclaration nodes")
        rendered.append(
            "(ContractItem.stateVar\n  "
            + state_var_decl_from_variable_node(decl, initial)
            + ")"
        )
    return rendered


def event_param_from_node(node: dict[str, Any]) -> str:
    if node.get("nodeType") != "VariableDeclaration":
        fail("event parameter must be a VariableDeclaration")
    type_name = node.get("typeName")
    if not isinstance(type_name, dict):
        fail("event parameter missing typeName")
    name = node.get("name")
    name_part = lean_option(lean_string(name)) if isinstance(name, str) and name else "none"
    indexed = "true" if node.get("indexed") is True else "false"
    return (
        "{ name := "
        + name_part
        + ", ty := "
        + type_from_node(type_name)
        + ", indexed := "
        + indexed
        + " }"
    )


def event_from_node(node: dict[str, Any]) -> str | None:
    if node.get("nodeType") != "EventDefinition":
        return None
    return "(ContractItem.eventDecl\n  " + event_decl_from_node(node) + ")"


def event_decl_from_node(node: dict[str, Any]) -> str:
    if node.get("nodeType") != "EventDefinition":
        fail("expected EventDefinition")
    name = node.get("name")
    params = node.get("parameters")
    if not isinstance(name, str) or not isinstance(params, dict):
        fail("EventDefinition missing name or parameters")
    param_nodes = params.get("parameters", [])
    if not isinstance(param_nodes, list):
        fail("EventDefinition.parameters.parameters must be a list")
    return (
        "{ name := "
        + lean_string(name)
        + ",\n"
        + "    params := "
        + lean_list([event_param_from_node(param) for param in param_nodes])
        + ",\n"
        + "    anonymous := "
        + ("true" if node.get("anonymous") else "false")
        + " }"
    )


def error_from_node(node: dict[str, Any]) -> str | None:
    if node.get("nodeType") != "ErrorDefinition":
        return None
    return "(ContractItem.errorDecl\n  " + error_decl_from_node(node) + ")"


def error_decl_from_node(node: dict[str, Any]) -> str:
    if node.get("nodeType") != "ErrorDefinition":
        fail("expected ErrorDefinition")
    name = node.get("name")
    params = node.get("parameters")
    if not isinstance(name, str) or not isinstance(params, dict):
        fail("ErrorDefinition missing name or parameters")
    param_nodes = params.get("parameters", [])
    if not isinstance(param_nodes, list):
        fail("ErrorDefinition.parameters.parameters must be a list")
    return (
        "{ name := "
        + lean_string(name)
        + ",\n"
        + "    params := "
        + lean_list([parameter_from_node(param) for param in param_nodes])
        + " }"
    )


def base_specifier_from_node(node: dict[str, Any]) -> str:
    if node.get("nodeType") != "InheritanceSpecifier":
        fail("base contract entry must be an InheritanceSpecifier")
    base_name = node.get("baseName")
    args = node.get("arguments", [])
    if not isinstance(base_name, dict):
        fail("InheritanceSpecifier missing baseName")
    if args is None:
        args = []
    if not isinstance(args, list):
        fail("InheritanceSpecifier.arguments must be a list")
    return "{ base := " + path_from_node(base_name) + ", args := " + args_from_nodes(args) + " }"


def struct_field_from_node(node: dict[str, Any]) -> str:
    if node.get("nodeType") != "VariableDeclaration":
        fail("struct field must be a VariableDeclaration")
    name = node.get("name")
    type_name = node.get("typeName")
    if not isinstance(name, str) or not name or not isinstance(type_name, dict):
        fail("struct field missing name or typeName")
    return "{ name := " + lean_string(name) + ", ty := " + type_from_node(type_name) + " }"


def struct_decl_from_node(node: dict[str, Any]) -> str:
    if node.get("nodeType") != "StructDefinition":
        fail("expected StructDefinition")
    name = node.get("name")
    members = node.get("members", [])
    if not isinstance(name, str) or not isinstance(members, list):
        fail("StructDefinition missing name or members")
    return (
        "{ name := "
        + lean_string(name)
        + ",\n"
        + "    fields := "
        + lean_list([struct_field_from_node(member) for member in members])
        + " }"
    )


def struct_from_node(node: dict[str, Any]) -> str | None:
    if node.get("nodeType") != "StructDefinition":
        return None
    return "(ContractItem.structDecl\n  " + struct_decl_from_node(node) + ")"


def enum_decl_from_node(node: dict[str, Any]) -> str:
    if node.get("nodeType") != "EnumDefinition":
        fail("expected EnumDefinition")
    name = node.get("name")
    members = node.get("members", [])
    if not isinstance(name, str) or not isinstance(members, list):
        fail("EnumDefinition missing name or members")
    cases = []
    for member in members:
        if not isinstance(member, dict) or member.get("nodeType") != "EnumValue":
            fail("EnumDefinition members must be EnumValue nodes")
        member_name = member.get("name")
        if not isinstance(member_name, str):
            fail("EnumValue missing name")
        cases.append(lean_string(member_name))
    return "{ name := " + lean_string(name) + ",\n" + "    cases := " + lean_list(cases) + " }"


def enum_from_node(node: dict[str, Any]) -> str | None:
    if node.get("nodeType") != "EnumDefinition":
        return None
    return "(ContractItem.enumDecl\n  " + enum_decl_from_node(node) + ")"


def user_value_type_decl_from_node(node: dict[str, Any]) -> str:
    if node.get("nodeType") != "UserDefinedValueTypeDefinition":
        fail("expected UserDefinedValueTypeDefinition")
    name = node.get("name")
    underlying = node.get("underlyingType")
    if not isinstance(name, str) or not isinstance(underlying, dict):
        fail("UserDefinedValueTypeDefinition missing name or underlyingType")
    return (
        "{ name := "
        + lean_string(name)
        + ",\n"
        + "    underlying := "
        + type_from_node(underlying)
        + " }"
    )


def user_value_type_from_node(node: dict[str, Any]) -> str | None:
    if node.get("nodeType") != "UserDefinedValueTypeDefinition":
        return None
    return "(ContractItem.userValueTypeDecl\n  " + user_value_type_decl_from_node(node) + ")"


def using_function_from_node(node: dict[str, Any]) -> str:
    definition = node.get("definition") or node.get("function")
    if not isinstance(definition, dict):
        fail("UsingForDirective function entry missing definition/function")
    operator = node.get("operator")
    operator_part = "none"
    if isinstance(operator, str) and operator:
        ref_id = definition.get("referencedDeclaration")
        param_count = FUNCTION_PARAM_COUNT_BY_ID.get(ref_id)
        operator_part = using_operator(operator, param_count)
    return (
        "{ function := "
        + path_from_node(definition)
        + ", operator? := "
        + operator_part
        + " }"
    )


def function_param_count_from_node(node: dict[str, Any]) -> int | None:
    if node.get("nodeType") != "FunctionDefinition":
        return None
    params = node.get("parameters")
    if not isinstance(params, dict):
        return None
    entries = params.get("parameters")
    if not isinstance(entries, list):
        return None
    return len(entries)


def collect_function_param_counts(ast: dict[str, Any]) -> dict[int, int]:
    counts: dict[int, int] = {}

    def visit(node: Any) -> None:
        if isinstance(node, dict):
            node_id = node.get("id")
            param_count = function_param_count_from_node(node)
            if isinstance(node_id, int) and param_count is not None:
                counts[node_id] = param_count
            for value in node.values():
                visit(value)
        elif isinstance(node, list):
            for value in node:
                visit(value)

    visit(ast)
    return counts


def collect_function_names_by_id(ast: dict[str, Any]) -> dict[int, str]:
    names: dict[int, str] = {}

    def visit(node: Any) -> None:
        if isinstance(node, dict):
            node_id = node.get("id")
            if (
                node.get("nodeType") == "FunctionDefinition"
                and isinstance(node_id, int)
                and isinstance(node.get("name"), str)
            ):
                names[node_id] = node["name"]
            for value in node.values():
                visit(value)
        elif isinstance(node, list):
            for value in node:
                visit(value)

    visit(ast)
    return names


def user_defined_operator_name(node: dict[str, Any]) -> str | None:
    """If this operator node resolves to a user-defined operator function
    (solc's `function` field is a non-null FunctionDefinition id), return the
    operator function's name; otherwise `None` for a plain built-in operator."""
    function_id = node.get("function")
    if not isinstance(function_id, int):
        return None
    name = FUNCTION_NAME_BY_ID.get(function_id)
    if not isinstance(name, str):
        fail(
            f"user-defined operator references unknown function id {function_id!r}"
        )
    return name


def using_decl_from_node(node: dict[str, Any]) -> str:
    if node.get("nodeType") != "UsingForDirective":
        fail("expected UsingForDirective")
    library_name = node.get("libraryName")
    function_list = node.get("functionList")
    if isinstance(library_name, dict):
        library_part = path_from_node(library_name)
        functions_part = "[]"
    elif isinstance(function_list, list):
        library_part = "{ segments := [] }"
        functions_part = lean_list([using_function_from_node(item) for item in function_list])
    else:
        fail("UsingForDirective missing libraryName or functionList")
    type_name = node.get("typeName")
    target_part = "none"
    if type_name is not None:
        if not isinstance(type_name, dict):
            fail("UsingForDirective.typeName must be an object")
        target_part = "some (" + type_from_node(type_name) + ")"
    return (
        "{ library := "
        + library_part
        + ",\n"
        + "    functions := "
        + functions_part
        + ",\n"
        + "    target := "
        + target_part
        + ",\n"
        + "    global := "
        + ("true" if node.get("global") else "false")
        + " }"
    )


def using_from_node(node: dict[str, Any]) -> str | None:
    if node.get("nodeType") != "UsingForDirective":
        return None
    return "(ContractItem.usingDecl\n  " + using_decl_from_node(node) + ")"


def pragma_from_node(node: dict[str, Any]) -> str | None:
    if node.get("nodeType") != "PragmaDirective":
        return None
    literals = node.get("literals", [])
    if not isinstance(literals, list) or not literals:
        fail("PragmaDirective missing literals")
    if not all(isinstance(part, str) for part in literals):
        fail("PragmaDirective literals must be strings")
    name = literals[0]
    value = "".join(literals[1:])
    return "SourceItem.pragma " + lean_string(name) + " " + lean_string(value)


def contract_kind(value: str) -> str:
    mapping = {
        "contract": "ContractKind.contract",
        "interface": "ContractKind.interface",
        "library": "ContractKind.library",
    }
    if value not in mapping:
        fail(f"unsupported contract kind {value!r}")
    return mapping[value]


def render_contract(contract: dict[str, Any]) -> str:
    name = contract.get("name")
    if not isinstance(name, str):
        fail("ContractDefinition missing name")
    nodes = contract.get("nodes", [])
    if not isinstance(nodes, list):
        fail("ContractDefinition.nodes must be a list")
    base_contracts = contract.get("baseContracts", [])
    if not isinstance(base_contracts, list):
        fail("ContractDefinition.baseContracts must be a list")
    items = []
    for node in nodes:
        if not isinstance(node, dict):
            continue
        node_type = node.get("nodeType")
        handled = False
        if node_type in ("StateVariableDeclaration", "VariableDeclaration"):
            handled = True
        items.extend(state_var_from_node(node))
        rendered_event = event_from_node(node)
        if rendered_event is not None:
            handled = True
            items.append(rendered_event)
        rendered_error = error_from_node(node)
        if rendered_error is not None:
            handled = True
            items.append(rendered_error)
        rendered_struct = struct_from_node(node)
        if rendered_struct is not None:
            handled = True
            items.append(rendered_struct)
        rendered_enum = enum_from_node(node)
        if rendered_enum is not None:
            handled = True
            items.append(rendered_enum)
        rendered_user_value_type = user_value_type_from_node(node)
        if rendered_user_value_type is not None:
            handled = True
            items.append(rendered_user_value_type)
        rendered_using = using_from_node(node)
        if rendered_using is not None:
            handled = True
            items.append(rendered_using)
        rendered_modifier = modifier_from_node(node)
        if rendered_modifier is not None:
            handled = True
            items.append(rendered_modifier)
        rendered = function_from_node(node)
        if rendered is not None:
            handled = True
            items.append(rendered)
        if handled:
            continue
        fail(f"unsupported ContractDefinition child node {node_type!r}")
    return (
        "{ kind := "
        + contract_kind(str(contract.get("contractKind", "contract")))
        + "\n"
        + "  name := "
        + lean_string(name)
        + "\n"
        + "  abstract := "
        + ("true" if contract.get("abstract") else "false")
        + "\n"
        + "  bases := "
        + lean_list([base_specifier_from_node(base) for base in base_contracts])
        + "\n"
        + "  items := "
        + lean_list(items)
        + " }"
    )


def source_item_from_node(node: dict[str, Any], contract_def_names: dict[int, str]) -> str | None:
    node_type = node.get("nodeType")
    rendered_pragma = pragma_from_node(node)
    if rendered_pragma is not None:
        return rendered_pragma
    if node_type == "ContractDefinition":
        identity = id(node)
        if identity not in contract_def_names:
            fail("ContractDefinition missing rendered definition")
        return "SourceItem.contract " + contract_def_names[identity]
    if node_type == "FunctionDefinition":
        return "SourceItem.freeFunction\n  " + function_decl_from_node(node, force_visibility_none=True)
    if node_type == "VariableDeclaration":
        if node.get("constant") is True or node.get("mutability") == "constant":
            return "SourceItem.freeConstant\n  " + state_var_decl_from_variable_node(node, force_visibility_none=True)
        fail("unsupported non-constant free variable declaration")
    if node_type == "EventDefinition":
        return "SourceItem.freeEvent\n  " + event_decl_from_node(node)
    if node_type == "ErrorDefinition":
        return "SourceItem.freeError\n  " + error_decl_from_node(node)
    if node_type == "StructDefinition":
        return "SourceItem.freeStruct\n  " + struct_decl_from_node(node)
    if node_type == "EnumDefinition":
        return "SourceItem.freeEnum\n  " + enum_decl_from_node(node)
    if node_type == "UserDefinedValueTypeDefinition":
        return "SourceItem.freeUserValueType\n  " + user_value_type_decl_from_node(node)
    if node_type == "UsingForDirective":
        return "SourceItem.usingDecl\n  " + using_decl_from_node(node)
    return None


def render_module(ast: dict[str, Any], source_name: str, contract_name: str, namespace: str, body_only: bool) -> str:
    global FUNCTION_PARAM_COUNT_BY_ID
    global FUNCTION_NAME_BY_ID
    FUNCTION_PARAM_COUNT_BY_ID = collect_function_param_counts(ast)
    FUNCTION_NAME_BY_ID = collect_function_names_by_id(ast)
    guard_no_unsupported_nodes(ast)
    contract = find_contract(ast, contract_name)
    contracts = contract_definitions(ast)
    segments = namespace_segments(namespace)
    lines = []
    if not body_only:
        lines.append("import SolidCore.Solidity.Checked")
        lines.append("import SolidCore.Witness.Checked")
        lines.append("")
    for segment in segments:
        lines.append(f"namespace {segment}")
    lines.append("")
    lines.append(f"def importedSourceName : String := {lean_string(source_name)}")
    lines.append("")
    contract_defs = []
    contract_def_names = {}
    selected_def = ""
    for index, item in enumerate(contracts):
        def_name = f"importedContractDecl{index}"
        contract_defs.append((def_name, item))
        contract_def_names[id(item)] = def_name
        if item is contract:
            selected_def = def_name
        lines.append(f"def {def_name} : ContractDecl :=")
        lines.append(render_contract(item))
        lines.append("")
    if not selected_def:
        fail(f"contract {contract_name!r} not found in contract definition list")
    lines.append("def importedContract : ContractDecl :=")
    lines.append("  " + selected_def)
    lines.append("")
    lines.append("def importedContracts : List ContractDecl :=")
    lines.append("  " + lean_list([def_name for def_name, _ in contract_defs]))
    lines.append("")
    ast_nodes = ast.get("nodes", [])
    if not isinstance(ast_nodes, list):
        fail("SourceUnit.nodes must be a list")
    source_items = []
    for node in ast_nodes:
        if not isinstance(node, dict):
            continue
        rendered = source_item_from_node(node, contract_def_names)
        if rendered is not None:
            source_items.append(rendered)
            continue
        fail(f"unsupported SourceUnit child node {node.get('nodeType')!r}")
    lines.append("def importedSourceUnit : SourceUnit :=")
    lines.append("  { items := " + lean_list(source_items) + " }")
    lines.append("")
    lines.append("def importedContractAccepted : Bool :=")
    lines.append("  TypeCheck.Result.isOk (TypeCheck.TypecheckedInput.checkedSourceUnit importedSourceUnit)")
    lines.append("")
    for segment in reversed(segments):
        lines.append(f"end {segment}")
    lines.append("")
    return "\n".join(lines)


def build_parser() -> argparse.ArgumentParser:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("source", type=Path)
    parser.add_argument("--contract")
    parser.add_argument("--solc", default="solc")
    parser.add_argument(
        "--namespace",
        default="SolidCore.Solidity.SolcAstImport.Generated",
    )
    parser.add_argument("--body-only", action="store_true")
    parser.add_argument(
        "--prune-unreachable",
        action="store_true",
        help="keep only the declarations reachable from the selected contract's "
             "entry points (docs/entry-point-pruning.md)",
    )
    parser.add_argument(
        "--drop-function",
        action="append",
        default=[],
        metavar="NAME",
        help="with --prune-unreachable: drop the selected contract's public/external "
             "functions NAME (repeatable), and code reachable only from them",
    )
    parser.add_argument(
        "--audit-coverage",
        action="store_true",
        help="print JSON coverage for solc AST node kinds and child fields instead of Lean",
    )
    return parser


def main(argv: Sequence[str] | None = None) -> int:
    # The generated Lean source may now contain non-ASCII characters (see
    # `lean_string`); Lean reads source as UTF-8, so force UTF-8 stdout instead
    # of relying on the locale, which could otherwise mangle or fail to encode
    # emitted code points.
    try:
        sys.stdout.reconfigure(encoding="utf-8")
    except (AttributeError, ValueError):
        pass
    parser = build_parser()
    args = parser.parse_args(argv)
    try:
        solc = resolve_executable(args.solc)
        source = args.source.resolve()
        source_name, ast = run_solc_ast(solc, source)
        if args.audit_coverage:
            print(json.dumps(frontend_coverage(ast), indent=2, sort_keys=True))
            return 0
        if not isinstance(args.contract, str):
            fail("--contract is required unless --audit-coverage is used")
        if args.drop_function and not args.prune_unreachable:
            fail("--drop-function requires --prune-unreachable")
        if args.prune_unreachable:
            prune_unreachable(ast, args.contract, args.drop_function)
        print(
            render_module(
                ast,
                source_name,
                args.contract,
                args.namespace,
                args.body_only,
            ),
            end="",
        )
        return 0
    except ImportError as exc:
        print(f"error: {exc}", file=sys.stderr)
        return 1


if __name__ == "__main__":
    raise SystemExit(main())
