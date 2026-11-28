// SPDX-License-Identifier: MIT
pragma solidity 0.8.35;

/// Access paths rooted at an internal call that returns a storage pointer:
/// `_book().entries[k].a`, `Entry storage e = _book().entries[k]`, and the
/// neighbouring forms (compound assignment, increment, delete, packed fields,
/// array elements, nested structs, a pointer returned through two calls).
contract StorageCallRootedPathTarget {
    struct Entry {
        uint128 a;
        uint104 b;
        uint24 c;
    }

    struct Inner {
        uint64 x;
        uint64 y;
    }

    struct Book {
        mapping(address => Entry) entries;
        Entry[] list;
        Inner inner;
        mapping(uint256 => Inner) nested;
        uint256 total;
    }

    Book private book;

    function _book() internal view returns (Book storage b) {
        b = book;
    }

    function _same(Book storage b) internal pure returns (Book storage) {
        return b;
    }

    function _entry(address k) internal view returns (Entry storage) {
        return _book().entries[k];
    }

    // --- mapping element member, write / read / bind ---------------------
    function setA(address k, uint128 v) external {
        _book().entries[k].a = v;
    }

    function getA(address k) external view returns (uint256) {
        return _book().entries[k].a;
    }

    function bindA(address k) external view returns (uint256) {
        Entry storage e = _book().entries[k];
        return e.a;
    }

    function bindWriteB(address k, uint104 v) external {
        Entry storage e = _book().entries[k];
        e.b = v;
    }

    function rebindA(address k1, address k2) external view returns (uint256) {
        Entry storage e = _book().entries[k1];
        e = _book().entries[k2];
        return e.a;
    }

    // --- packed neighbours ------------------------------------------------
    function setC(address k, uint24 v) external {
        _book().entries[k].c = v;
    }

    function getAll(address k) external view returns (uint256, uint256, uint256) {
        return (_book().entries[k].a, _book().entries[k].b, _book().entries[k].c);
    }

    // --- compound assignment / increment / delete ---------------------------
    function addA(address k, uint128 v) external {
        _book().entries[k].a += v;
    }

    function incC(address k) external returns (uint256) {
        return ++_book().entries[k].c;
    }

    function deleteB(address k) external {
        delete _book().entries[k].b;
    }

    function deleteEntry(address k) external {
        delete _book().entries[k];
    }

    // --- array elements -----------------------------------------------------
    function pushEntry() external {
        _book().list.push();
    }

    function setListA(uint256 i, uint128 v) external {
        _book().list[i].a = v;
    }

    function getListA(uint256 i) external view returns (uint256) {
        return _book().list[i].a;
    }

    function bindListA(uint256 i) external view returns (uint256) {
        Entry storage e = _book().list[i];
        return e.a;
    }

    // --- nested struct members ---------------------------------------------
    function setInnerY(uint64 v) external {
        _book().inner.y = v;
    }

    function getInnerY() external view returns (uint256) {
        return _book().inner.y;
    }

    function setNestedX(uint256 i, uint64 v) external {
        _book().nested[i].x = v;
    }

    function getNestedX(uint256 i) external view returns (uint256) {
        Inner storage n = _book().nested[i];
        return n.x;
    }

    // --- pointer returned through two calls ---------------------------------
    function viaTwoCallsA(address k) external view returns (uint256) {
        return _entry(k).a;
    }

    function setViaTwoCallsB(address k, uint104 v) external {
        _entry(k).b = v;
    }

    function viaSameA(address k) external view returns (uint256) {
        return _same(_book()).entries[k].a;
    }

    function addTotal(uint256 v) external returns (uint256) {
        _book().total += v;
        return _book().total;
    }
}
