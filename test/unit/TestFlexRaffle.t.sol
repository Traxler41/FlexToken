//SPDX-License-Identifier: MIT
pragma solidity ^0.8.18;

import {Test, console} from "forge-std/Test.sol";
import {FlexRaffle} from "../../src/FlexRaffle.sol";
import {FlexToken} from "../../src/FlexToken.sol";
import {MockV3Aggregator} from "../../test/mocks/MockV3Aggregator.sol";

contract TestFlexRaffle is Test {
    FlexRaffle flexRaffle;
    FlexToken flexToken;
    MockV3Aggregator mockFeed = new MockV3Aggregator(8, 2000e8);

    uint256 constant TOTAL_SUPPLY = 1000;
    uint256 constant DECIMALS = 1e18;

    uint256 constant SEND_VALUE = 0.0025 ether;
    uint256 constant STARTING_BALANCE = 10 ether;

    address USER = makeAddr("user");
    address USER2 = makeAddr("user2");

    function setUp() public {
        flexToken = new FlexToken(TOTAL_SUPPLY);
        flexRaffle = new FlexRaffle(address(mockFeed), address(flexToken));

        flexToken.transfer(address(flexRaffle), TOTAL_SUPPLY * DECIMALS);

        vm.deal(USER, STARTING_BALANCE);
        vm.deal(USER2, STARTING_BALANCE);
    }

    function testOwnerOfFlexToken() public view {
        assertEq(flexToken.getOwner(), address(this));
    }

    function testReceiveToken() public {
        vm.startPrank(USER);
        flexRaffle.receiveToken{value: SEND_VALUE}();
        vm.stopPrank();

        uint256 tokenBalance = flexToken.balanceOf(USER);

        assertEq(tokenBalance, 2 * DECIMALS);
    }

    function testEnterRaffle() public {
        flexRaffle.activateRaffle();

        vm.startPrank(USER);
        flexRaffle.receiveToken{value: SEND_VALUE}();
        flexToken.approve(address(flexRaffle), SEND_VALUE);
        flexRaffle.enterRaffle(25);
        vm.stopPrank();

        bool checkParticipated = flexRaffle.getAlreadyParticipated(USER);

        assertEq(checkParticipated, true);
    }

    function testEnterRaffleWithoutFLX() public {
        flexRaffle.activateRaffle();

        vm.startPrank(USER);
        vm.expectRevert(FlexRaffle.FlexRaffle__NoFLXToken.selector);
        flexRaffle.enterRaffle(25);
        vm.stopPrank();

        bool checkParticipated = flexRaffle.getAlreadyParticipated(USER);
        assertEq(checkParticipated, false);
    }

    function testEnterRaffleMoreThanOnce() public {
        flexRaffle.activateRaffle();

        vm.startPrank(USER);

        flexRaffle.receiveToken{value: SEND_VALUE}();
        flexToken.approve(address(flexRaffle), SEND_VALUE);
        flexRaffle.enterRaffle(25);
        vm.expectRevert(
            FlexRaffle.FlexRaffle__UserParticipatesOnlyOnce.selector
        );
        flexRaffle.enterRaffle(25);

        vm.stopPrank();

        bool checkParticipated = flexRaffle.getAlreadyParticipated(USER);
        assertEq(checkParticipated, true);
    }

    function testEnterRaffleWhenNotActive() public {
        vm.startPrank(USER);
        flexRaffle.receiveToken{value: SEND_VALUE}();
        flexToken.approve(address(flexRaffle), SEND_VALUE);
        vm.expectRevert(FlexRaffle.FlexRaffle__RaffleNotActive.selector);
        flexRaffle.enterRaffle(25);
        vm.stopPrank();

        bool checkParticipated = flexRaffle.getAlreadyParticipated(USER);
        assertEq(checkParticipated, false);
    }

    function testExecuteRaffle() public {
        flexRaffle.activateRaffle();

        vm.startPrank(USER);
        flexRaffle.receiveToken{value: SEND_VALUE}();
        flexToken.approve(address(flexRaffle), SEND_VALUE);
        flexRaffle.enterRaffle(25);
        vm.stopPrank();

        vm.prank(address(this));
        flexRaffle.executeRaffle();

        uint256 winnerBalance = flexToken.balanceOf(USER);

        assertEq(winnerBalance, 2 * DECIMALS);
    }

    function testExecuteRaffleWhenNotOwner() public {
        vm.prank(USER);
        vm.expectRevert();
        flexRaffle.executeRaffle();
    }

    function testActivateRaffleWhenNotOwner() public {
        vm.prank(USER);
        vm.expectRevert();
        flexRaffle.activateRaffle();
    }

    function testDeactivateRaffleWhenNotOwner() public {
        vm.prank(USER);
        vm.expectRevert();
        flexRaffle.deactivateRaffle();
    }
}
