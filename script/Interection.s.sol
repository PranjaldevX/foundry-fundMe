//SPDX-License-Identifier : MIT
pragma solidity ^0.8.18;

// we we create  a FundMe and withdraw script

import{Script,console} from "forge-std/Script.sol";
//Since every deployment generates a new contract address, we track the latest deployed address automatically so that frontends, tests, and bots always interact with the correct contract without manual updates.
import{DevOpsTools} from "foundry-devops/src/DevOpsTools.sol";
import{FundMe} from "../src/FundMe.sol";

contract FundFundMe is Script {
    uint256 constant SEND_VALUE = .1 ether;
    function fundFundMe(address mostRecentlyDeployed) external{
        
        FundMe(payable(mostRecentlyDeployed)).fund{value: SEND_VALUE}();
        
        console.log("Funded FundMe with %s", SEND_VALUE);
    }
    function run() external{
        vm.startBroadcast();
        //address most recently deployed FundMe contract
        address mostRecentlyDeployed = DevOpsTools.get_most_recent_deployment("FundMe",block.chainid);
        FundFundMe(mostRecentlyDeployed);
        vm.stopBroadcast();
    }
}

contract WithdrawFundMe is Script {
    uint256 constant SEND_VALUE = .1 ether;
    function withdrawFundMe(address mostRecentlyDeployed) external{
        vm.startBroadcast();
        FundMe(payable(mostRecentlyDeployed)).withdraw();
        vm.startBroadcast();
        
        //console.log("Funded FundMe with %s", SEND_VALUE);
    }
    function run() external{
        vm.startBroadcast();
        //address most recently deployed FundMe contract
        address mostRecentlyDeployed = DevOpsTools.get_most_recent_deployment("FundMe",block.chainid);
        WithdrawFundMe(mostRecentlyDeployed);
        vm.stopBroadcast();
    }
}