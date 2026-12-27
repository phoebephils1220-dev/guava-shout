// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import {Test, Actor} from "@goodbuild/Test.sol";
import {ERC20} from "@openzeppelin/contracts/token/ERC20/ERC20.sol";

interface PaymentObserver { function onFixturePayment() external; }

contract CallbackDollar is ERC20 {
    PaymentObserver private observer;
    uint256 public callbacks;

    constructor() ERC20("Test Dollar", "TEST") {}
    function mint(address to, uint256 amount) external { _mint(to, amount); }
    function observe(PaymentObserver next) external { observer = next; }

    function _update(address from, address to, uint256 amount) internal override {
        super._update(from, to, amount);
        PaymentObserver next = observer;
        if (address(next) != address(0)) {
            delete observer;
            ++callbacks;
            next.onFixturePayment();
        }
    }
}

import {GuavaShoutc186} from "../GuavaShoutc186.sol";

contract GuavaShoutc186Test is Test, PaymentObserver {
    CallbackDollar private gd;
    GuavaShoutc186 private app;
    Actor private guest;
    Actor private another;
    bool private nestedBlocked;

    function setUp() public {
        gd = new CallbackDollar();
        app = new GuavaShoutc186(gd, address(this));
        guest = newActor();
        another = newActor();
        gd.mint(address(this), 10000 ether);
        gd.mint(address(guest), 10000 ether);
        gd.approve(address(app), 10000 ether);
        
    }

    function testExploitUnauthorizedCall() public {
        app.offer("Story", "Reel", 100 ether, 3);
        expectRevert(guest, address(app), abi.encodeCall(app.takeDown, (0)), "only the offerer takes it down");
        expectRevert(guest, address(app), abi.encodeCall(app.settle, (0)), "nothing to settle yet");
        expectRevert(guest, address(app), abi.encodeCall(app.looksGood, (0)), "nothing to approve yet");
        assertEq(app.held(), 100 ether, "the deposit stays put");
    }

    function testExploitReentrancy() public {
        gd.observe(this);
        app.offer("Story", "Reel", 100 ether, 3);
        assertEq(gd.callbacks(), 1, "ERC20 observer ran during payment");
        assertTrue(nestedBlocked, "the nested operation was blocked");
        assertEq(app.held(), 100 ether, "one deposit");
    }

    function onFixturePayment() external {
        require(msg.sender == address(gd));
        try app.offer("Story", "Reel", 100 ether, 3) {} catch { nestedBlocked = true; }
    }

    function testOwnerIsTheWalletPassedIn() public {
        assertEq(app.publisher(), address(this), "the wallet passed in is the publisher");
    }

    
}
