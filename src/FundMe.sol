// SPDX-License-Identifier: MIT
pragma solidity ^0.8.18;

/*EVM-level execution (automatic)

Because the function is payable:

Ethereum accepts the ETH

ETH is automatically added to:

address(this).balance


⚠️ No line of code manually adds ETH — the EVM does this.*/

// The AggregatorV3Interface(used to read trusted, real world price data(eg ETH/USD) inside a smart contract) might be at a different location than what was in the video!
import {AggregatorV3Interface} from "chainlink/contracts/src/v0.8/interfaces/AggregatorV3Interface.sol"; 

import {PriceConverter} from "src/PriceConverter.sol";

error FundME_NotOwner();  /*This declares a custom error in Solidity.
It is used to revert a transaction with less gas cost compared to require() strings.*/

contract FundMe {
    using PriceConverter for uint256;

    mapping(address => uint256) private s_addressToAmountFunded;
    address[] public s_funders;

    // Could we make this constant?  /* hint: no! We should make it immutable! */
    address private /* immutable */ i_owner;
    uint256 public constant MINIMUM_USD = 5 * 10 ** 18;
    AggregatorV3Interface private s_priceFeed;

    constructor(address priceFeed) {   
        i_owner = msg.sender;
        s_priceFeed = AggregatorV3Interface(priceFeed);
        /*priceFeed is just an address, while s_priceFeed expects an AggregatorV3Interface type.
        “Trust me — at this address there exists a contract that follows AggregatorV3Interface.”*/
    }

    function fund() public payable {
        // require((msg.value).getConversionRate() >= MINIMUM_USD, "You need to spend more ETH!");
        require(PriceConverter.getConversionRate(msg.value,s_priceFeed) >= MINIMUM_USD, "You need to spend more ETH!");
        s_addressToAmountFunded[msg.sender] += msg.value;
        s_funders.push(msg.sender);
    }

    function getVersion() public view returns (uint256) {
        //AggregatorV3Interface priceFeed = AggregatorV3Interface(0x694AA1769357215DE4FAC081bf1f309aDC325306);
        // return priceFeed.version();
        return s_priceFeed.version();
    }

    modifier onlyOwner() {
        // require(msg.sender == owner);
        if (msg.sender != i_owner) revert FundME_NotOwner();  //custom error has been used to minimize gas fee.
        _;
    }
    function cheapWithdraw() public onlyOwner {
        uint256 funderLength = s_funders.length;
        for(uint256 idx = 0; idx<funderLength; idx++ ){
            address funder = s_funders[idx];
            s_addressToAmountFunded[funder] = 0; 
        }
        s_funders = new address[](0);
         (bool callSuccess,) = payable(msg.sender).call{value: address(this).balance}("");
        require(callSuccess, "Call failed");
    }

    function withdraw() public onlyOwner {
        for (uint256 funderIndex = 0; funderIndex < s_funders.length; funderIndex++) {
            address funder = s_funders[funderIndex];
            s_addressToAmountFunded[funder] = 0;
        }
        s_funders = new address[](0);
        // // transfer
        // payable(msg.sender).transfer(address(this).balance);

        // // send
        // bool sendSuccess = payable(msg.sender).send(address(this).balance);
        // require(sendSuccess, "Send failed");

        // call
        (bool callSuccess,) = payable(msg.sender).call{value: address(this).balance}("");
        require(callSuccess, "Call failed");
    }
    // Explainer from: https://solidity-by-example.org/fallback/
    // Ether is sent to contract
    //      is msg.data empty?
    //          /   \
    //         yes  no
    //         /     \
    //    receive()?  fallback()
    //     /   \
    //   yes   no
    //  /        \
    //receive()  fallback()

    fallback() external payable {
        fund();
    }

    receive() external payable {
        fund();
    }
    //View/pure function

    function grtAddressToAmountFunded(address fundingAddress) external view returns(uint256){
        return s_addressToAmountFunded[fundingAddress];
    }
    function getFunder(uint256 index) external view returns(address){
        return s_funders[index];
    }
    function getOwner() external view returns(address){
        return i_owner;
    }
} 

// Concepts we didn't cover yet (will cover in later sections)
// 1. Enum
// 2. Events
// 3. Try / Catch
// 4. Function Selector
// 5. abi.encode / decode
// 6. Hash with keccak256
// 7. Yul / Assembly