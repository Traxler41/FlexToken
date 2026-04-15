//SPDX-License-Identifier: MIT
pragma solidity ^0.8.18;

import {FlexToken} from "./FlexToken.sol";
import {PriceConverter} from "./PriceConverter.sol";
import {AggregatorV3Interface} from "@chainlink/contracts/src/v0.8/interfaces/AggregatorV3Interface.sol";

contract FlexRaffle {
    using PriceConverter for uint256;

    uint256 public constant ENTRY_FEE = 5;
    uint256 public constant DECIMALS = 1e18;
    uint256 public constant TOTAL_SUPPLY = 100000000;
    uint256 public constant TOKENS_PER_BUY = 2;
    uint256 public constant RAFFLE_ENTRY_TOKEN_AMOUNT = 1;

    bool enterToRaffle = false;

    address public i_owner;
    address[] public s_participants;

    uint256 private s_introduceRandomness;

    mapping(address => bool) s_hasAlreadyParticipated;

    AggregatorV3Interface s_priceFeed;
    FlexToken flexToken;

    ///////////////////////////////
    ///////// ERROR //////////////
    /////////////////////////////
    error FlexRaffle__NotEnoughEntryFee();
    error FlexRaffle__NotOwner();
    error FlexRaffle__RaffleNotActive();
    error FlexRaffle__FailedToEnterRaffle();
    error FlexRaffle__NoFLXToken();
    error FlexRaffle__TokenTransferFailed();
    error FlexRaffle__UserParticipatesOnlyOnce();

    ////////////////////////////////
    ///////// EVENTS //////////////
    //////////////////////////////

    event FlexRaffle__RaffleExecuted();
    event FlexRaffle__UserEnteredInRaffle();

    ////////////////////////////
    ////// MODIFIER ///////////
    //////////////////////////
    modifier onlyOwner() {
        require(i_owner == msg.sender, FlexRaffle__NotOwner());
        _;
    }

    modifier raffleIsActive() {
        require(enterToRaffle, FlexRaffle__RaffleNotActive());
        _;
    }

    modifier userHasFLX() {
        require(flexToken.balanceOf(msg.sender) != 0, FlexRaffle__NoFLXToken());
        _;
    }

    modifier userParticipatesOnce() {
        require(
            !s_hasAlreadyParticipated[msg.sender],
            FlexRaffle__UserParticipatesOnlyOnce()
        );
        _;
    }

    /////////////////////////
    /// CONSTRUCTOR ////////
    ///////////////////////

    constructor(address priceFeed, address tokenAddress) {
        i_owner = msg.sender;
        s_priceFeed = AggregatorV3Interface(priceFeed);

        flexToken = FlexToken(tokenAddress);
    }

    ////////////////////////////
    //// PRIVATE FUNCTIONS ////
    //////////////////////////

    function resetRaffle() private {}

    ////////////////////////////
    //// PUBLIC FUNCTIONS ////
    //////////////////////////

    function activateRaffle() public onlyOwner {
        enterToRaffle = true;
    }

    function deactivateRaffle() public onlyOwner {
        enterToRaffle = false;
    }

    function executeRaffle() public onlyOwner {
        address addressOfWinner = s_participants[
            s_introduceRandomness % s_participants.length
        ];

        bool success = flexToken.transfer(
            addressOfWinner,
            s_participants.length
        );
        require(success, FlexRaffle__TokenTransferFailed());
        emit FlexRaffle__RaffleExecuted();
    }

    function receiveToken() public payable returns (bool) {
        require(
            msg.value.getConversionRate(s_priceFeed) >= ENTRY_FEE,
            FlexRaffle__NotEnoughEntryFee()
        );

        bool success = flexToken.transfer(
            msg.sender,
            (TOKENS_PER_BUY * DECIMALS)
        );
        return success;
    }

    function enterRaffle(
        uint256 _randomNumber
    ) public userHasFLX userParticipatesOnce raffleIsActive returns (bool) {
        bool success = flexToken.transferFrom(
            msg.sender,
            address(this),
            RAFFLE_ENTRY_TOKEN_AMOUNT
        );

        s_introduceRandomness += _randomNumber;
        s_hasAlreadyParticipated[msg.sender] = true;
        require(success, FlexRaffle__TokenTransferFailed());
        s_participants.push(msg.sender);
        emit FlexRaffle__UserEnteredInRaffle();

        return success;
    }

    /////////////////////////////
    /// GETTER FUNCTION ////////
    ///////////////////////////

    function getOwner() public view returns (address) {
        return i_owner;
    }

    function getFlexToken() public view returns (FlexToken) {
        return flexToken;
    }

    function getAlreadyParticipated(
        address _participantAddress
    ) public view returns (bool) {
        return s_hasAlreadyParticipated[_participantAddress];
    }
}
