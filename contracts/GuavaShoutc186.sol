// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;
import {IERC20} from "@openzeppelin/contracts/token/ERC20/IERC20.sol";
import {SafeERC20} from "@openzeppelin/contracts/token/ERC20/utils/SafeERC20.sol";

import {GoodBuildContext} from "./goodbuild/GoodBuildContext.sol";
import {ReentrancyGuard} from "@openzeppelin/contracts/utils/ReentrancyGuard.sol";

error AlreadySetUp();
error NotForThisWallet();
error CheckTheDetails();
error NotOpenRightNow();
error AlreadyDone();
error NothingToCollect();

abstract contract StudioApp is ReentrancyGuard, GoodBuildContext {
    using SafeERC20 for IERC20;

    IERC20 public immutable gd;
    /// The person this app belongs to: their own wallet, passed in, because GoodBuild's daily contract deploys it.
    address public publisher;
    /// G$ this app holds for people. Never more than its balance.
    uint256 public held;

    event MoneyIn(address indexed from, uint256 amount);
    event MoneyOut(address indexed to, uint256 amount);

    constructor(IERC20 gd_, address publisher_) {
        gd = gd_;
        if (publisher_ != address(0)) _start(publisher_);
    }

    /// Runs only while a pointer to the master is being created: a contract has no code until its creation ends.
    function setUp(address publisher_) external {
        if (address(this).code.length != 0 || publisher_ == address(0)) revert AlreadySetUp();
        _start(publisher_);
    }

    function _start(address publisher_) private {
        publisher = publisher_;
        _begin();
    }

    function _begin() internal virtual {}

    modifier onlyPublisher() {
        if (_msgSender() != publisher) revert NotForThisWallet();
        _;
    }

    function _take(uint256 amount) internal {
        if (amount == 0) revert CheckTheDetails();
        held += amount;
        emit MoneyIn(_msgSender(), amount);
        gd.safeTransferFrom(_msgSender(), address(this), amount);
    }

    function _give(address to, uint256 amount) internal {
        if (amount == 0) return;
        held -= amount;
        emit MoneyOut(to, amount);
        gd.safeTransfer(to, amount);
    }

    function _words(string calldata text) internal pure {
        if (bytes(text).length == 0 || bytes(text).length > 96) revert CheckTheDetails();
    }

    /// Longer writing: a page, a pitch, a message.
    function _long(string calldata text) internal pure {
        if (bytes(text).length == 0 || bytes(text).length > 280) revert CheckTheDetails();
    }

    /// Which records a page holds, newest first: the place after its newest one, and how many it has.
    function _page(uint256 count, uint256 back, uint256 size) internal pure returns (uint256 top, uint256 shown) {
        top = back > count / size ? 0 : count - back * size;
        shown = _min(top, size);
    }

    function _pages(uint256 count, uint256 size) internal pure returns (uint256) { return count == 0 ? 1 : (count + size - 1) / size; }

    function _min(uint256 a, uint256 b) internal pure returns (uint256) {
        return a < b ? a : b;
    }
}

contract GuavaShoutc186 is StudioApp {
    constructor(IERC20 gd_, address publisher_) StudioApp(gd_, publisher_) {}

    struct Swap { uint256 id; address one; address two; string oneDoes; string twoDoes; string oneProof; string twoProof; bool oneGood; bool twoGood; uint256 deposit; uint256 length; uint256 ends; uint8 state; }
    struct Look { uint256 time; uint256 pages; uint256 swaps; uint256 finished; uint256 done; uint256 safe; Swap[] list; }

    /// state: 0 open, 1 on, 2 finished, 3 taken down. oneGood means person one is happy with two's post.
    uint256 public finished;
    Swap[] private swaps;
    mapping(address => uint256) public doneBy;

    function offer(string calldata iDo, string calldata youDo, uint256 deposit, uint256 days_) external nonReentrant {
        _words(iDo);
        _words(youDo);
        if (days_ == 0 || days_ > 30) revert CheckTheDetails();
        Swap storage swap = swaps.push();
        (swap.id, swap.one, swap.oneDoes, swap.twoDoes) = (swaps.length - 1, _msgSender(), iDo, youDo);
        (swap.deposit, swap.length) = (deposit, days_ * 1 days);
        _take(deposit);
    }

    function takeDown(uint256 id) external nonReentrant {
        Swap storage swap = _swap(id, 0);
        if (swap.one != _msgSender()) revert NotForThisWallet();
        swap.state = 3;
        _give(swap.one, swap.deposit);
    }

    function accept(uint256 id, uint256 deposit) external nonReentrant {
        Swap storage swap = _swap(id, 0);
        if (swap.one == _msgSender() || deposit != swap.deposit) revert CheckTheDetails();
        (swap.two, swap.state, swap.ends) = (_msgSender(), 1, block.timestamp + swap.length);
        _take(deposit);
    }

    function posted(uint256 id, string calldata link) external {
        Swap storage swap = _swap(id, 1);
        if (block.timestamp >= swap.ends) revert NotOpenRightNow();
        _words(link);
        if (_msgSender() == swap.one) swap.oneProof = link;
        else if (_msgSender() == swap.two) swap.twoProof = link;
        else revert NotForThisWallet();
    }

    function looksGood(uint256 id) external nonReentrant {
        Swap storage swap = _swap(id, 1);
        if (_msgSender() == swap.one && bytes(swap.twoProof).length != 0) swap.oneGood = true;
        else if (_msgSender() == swap.two && bytes(swap.oneProof).length != 0) swap.twoGood = true;
        else revert NotOpenRightNow();
        if (swap.oneGood && swap.twoGood) _finish(swap, swap.deposit, swap.deposit);
    }

    /// After the last day anyone can settle it, by who posted.
    function settle(uint256 id) external nonReentrant {
        Swap storage swap = _swap(id, 1);
        if (block.timestamp < swap.ends) revert NotOpenRightNow();
        bool one = bytes(swap.oneProof).length != 0;
        bool two = bytes(swap.twoProof).length != 0;
        uint256 all = swap.deposit * 2;
        if (one == two) _finish(swap, swap.deposit, swap.deposit);
        else _finish(swap, one ? all : 0, two ? all : 0);
    }

    function _finish(Swap storage swap, uint256 toOne, uint256 toTwo) private {
        swap.state = 2;
        ++finished;
        if (toOne != 0) ++doneBy[swap.one];
        if (toTwo != 0) ++doneBy[swap.two];
        _give(swap.one, toOne);
        _give(swap.two, toTwo);
    }

    function _swap(uint256 id, uint8 state) private view returns (Swap storage) {
        if (id >= swaps.length || swaps[id].state != state) revert NotOpenRightNow();
        return swaps[id];
    }

    function look(address user, uint256 back) external view returns (Look memory v) {
        (uint256 top, uint256 size) = _page(swaps.length, back, 12);
        v = Look(block.timestamp, _pages(swaps.length, 12), swaps.length, finished, doneBy[user], held, new Swap[](size));
        for (uint256 i; i < size; ++i) v.list[i] = swaps[top - 1 - i];
    }
}
