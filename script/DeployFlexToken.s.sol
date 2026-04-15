//SPDX-License-Identifier: MIT
pragma solidity ^0.8.18;

import {Script} from "forge-std/Script.sol";
import {FlexToken} from "../src/FlexToken.sol";

contract DeployFlexToken is Script {
    FlexToken flexToken;

    function run(uint256 _initialSupply) public returns (FlexToken) {
        vm.startBroadcast();
        flexToken = new FlexToken(_initialSupply);
        vm.stopBroadcast();

        return flexToken;
    }
}