//SPDX-License-Identifier: MIT
pragma solidity ^0.8.18;

import {Script} from "forge-std/Script.sol";
import {FlexRaffle} from "../src/FlexRaffle.sol";
import {FlexToken} from "../src/FlexToken.sol";
import {HelperConfig} from "./HelperConfig.s.sol";

contract DeployFlexRaffle is Script {
    uint256 public constant TOTAL_SUPPLY = 100000000;

    function run() public returns (FlexRaffle, FlexToken) {
        HelperConfig helperConfig = new HelperConfig();
        address ethPriceInUsd = helperConfig.activeNetworkConfig();

        vm.startBroadcast();

        FlexToken flexToken = new FlexToken(TOTAL_SUPPLY);

        FlexRaffle flexRaffle = new FlexRaffle(
            ethPriceInUsd, 
            address(flexToken)
        );

        flexToken.transfer(address(flexRaffle), TOTAL_SUPPLY * 1e18);

        vm.stopBroadcast();

        return (flexRaffle, flexToken);
    }
}