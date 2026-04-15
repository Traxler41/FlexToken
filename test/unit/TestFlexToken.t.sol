//SPDX-License-Identifier: MIT
pragma solidity ^0.8.18;

import {Test, console} from "forge-std/Test.sol";
import {FlexToken} from "../../src/FlexToken.sol";

contract TestFlexToken is Test {
    FlexToken flexToken;
    uint256 constant INITIAL_BALANCE = 10;
    uint256 public constant TOTAL_SUPPLY = 1000;
    uint256 constant DECIMALS = 1e18;

    address USER = makeAddr("user");
    address USER2 = makeAddr("user2");

    function setUp() public {
        flexToken = new FlexToken(TOTAL_SUPPLY);

        vm.deal(USER, INITIAL_BALANCE);
        vm.deal(USER2, INITIAL_BALANCE);
    }

    function testTokenName() public view {
        assertEq(
            abi.encodePacked(flexToken.name()),
            abi.encodePacked("FlexToken")
        );
    }

    function testTokenSymbol() public view {
        assertEq(abi.encodePacked(flexToken.symbol()), abi.encodePacked("FLX"));
    }

    function testOwnerofFlexToken() public view {
        console.log("Owner of Flex Token=", flexToken.owner());
        console.log("Address of the Test Contract=", msg.sender);
        assertEq(flexToken.owner(), address(this));
    }

    function testMinting() public view {
        assertEq(flexToken.balanceOf(address(this)), TOTAL_SUPPLY * DECIMALS);
    }

    function testPauseMechanism() public {
        address ownerOfFlexToken = flexToken.owner();

        vm.prank(ownerOfFlexToken);
        flexToken.pause();

        vm.expectRevert();

        flexToken.transfer(USER, INITIAL_BALANCE);
    }

    function testTransferTokenViaThirdParty() public {
        address ownerOfFlexToken = flexToken.owner();

        vm.prank(ownerOfFlexToken);
        flexToken.approve(USER, INITIAL_BALANCE);

        vm.startPrank(USER);
        flexToken.transferFrom(ownerOfFlexToken, USER2, INITIAL_BALANCE);
        vm.stopPrank();

        assertEq(flexToken.balanceOf(USER2), INITIAL_BALANCE);
    }

    function testTransferTokenViaThirdPartyWhenPaused() public {
        address ownerOfFlexToken = flexToken.owner();

        vm.startPrank(ownerOfFlexToken);
        flexToken.approve(USER, INITIAL_BALANCE);
        flexToken.pause();
        vm.stopPrank();

        vm.startPrank(USER);
        vm.expectRevert();
        flexToken.transferFrom(ownerOfFlexToken, USER2, INITIAL_BALANCE);
        vm.stopPrank();
    }

    function testBurning() public {
        address ownerOfFlexToken = flexToken.owner();

        vm.prank(ownerOfFlexToken);
        flexToken.burn(INITIAL_BALANCE);

        assertEq(
            flexToken.balanceOf(ownerOfFlexToken),
            (TOTAL_SUPPLY * DECIMALS) - INITIAL_BALANCE
        );
    }

    function testBurningWhenPaused() public {
        address ownerOfFlexToken = flexToken.owner();

        vm.prank(ownerOfFlexToken);
        flexToken.pause();

        vm.expectRevert();
        flexToken.burn(INITIAL_BALANCE);
    }

    function testUnpauseMechanism() public {
        address ownerOfFlexToken = flexToken.owner();

        vm.prank(ownerOfFlexToken);
        flexToken.pause();
        vm.prank(ownerOfFlexToken);
        flexToken.unpause();
        flexToken.transfer(USER, INITIAL_BALANCE);

        assertEq(flexToken.balanceOf(USER), INITIAL_BALANCE);
    }

    function testUnpauseMechanismByNonOwner() public {
        address ownerOfFlexToken = flexToken.owner();

        vm.prank(ownerOfFlexToken);
        flexToken.pause();
        vm.prank(USER);
        vm.expectRevert();
        flexToken.unpause();
    }
}
