//SPDX-License-Identifier: MIT
pragma solidity ^0.8.18;

import {ERC20} from "@openzeppelin/contracts/token/ERC20/ERC20.sol";
import {Ownable} from "@openzeppelin/contracts/access/Ownable.sol";
import {Pausable} from "@openzeppelin/contracts/utils/Pausable.sol";
import {ERC20Burnable} from "@openzeppelin/contracts/token/ERC20/extensions/ERC20Burnable.sol";

contract FlexToken is ERC20, Ownable, Pausable, ERC20Burnable {
    uint256 constant DECIMALS = 1e18;

    address immutable i_owner;

    constructor(uint256 _initialSupply) ERC20("FlexToken", "FLX") Ownable(msg.sender) {
        i_owner = msg.sender;

        _mint(msg.sender, _initialSupply * DECIMALS);
    }

    function pause() public onlyOwner {
        _pause();
    }

    function unpause() public onlyOwner {
        _unpause();
    }

    function _update(address from, address to, uint256 value) internal override(ERC20) whenNotPaused {
        super._update(from, to, value);
    }

    //////////////////////////////
    ////// GETTER FUNCTION //////
    ////////////////////////////

    function getOwner() public view returns (address) {
        return i_owner;
    }


    function getTokenAddress() public view returns (address) {
        return address(this);
    }
}