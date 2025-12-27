// SPDX-License-Identifier: MIT
pragma solidity ^0.8.18;

import {Test, console} from "forge-std/Test.sol";
import {DeployFundMe} from "../../script/DeployFundMe.s.sol";
import {FundMe} from "../../src/FundMe.sol";
import {FundFundMe, WithdrawFundMe} from "../../script/Interection.s.sol";

contract InterectionTest is Test {
    FundMe fundMe;

    uint256 constant SEND_VALUE = 5e18;
    address USER = makeAddr("user");
    uint256 constant STARTING_BALANCE = 10e18;

    function setUp() external {
        DeployFundMe deploy = new DeployFundMe();
        fundMe = deploy.run();

        vm.deal(USER, STARTING_BALANCE);
    }

//     function testUserCanFundInterection() public {
//     FundFundMe fundFundMe = new FundFundMe();

//     // Recommendation 1: fund the interaction contract
//     vm.deal(address(fundFundMe), SEND_VALUE);

//     vm.prank(USER);
//     fundFundMe.fundFundMe(address(fundMe));
//     WithdrawFundMe withdrawFundMe = new WithdrawFundMe();
//     withdrawFundMe.withdrawFundMe(address(fundMe));
//     address currAddress = fundMe.getFunder(0);
//     assertEq(address(fundMe).balance, 0);
   
// }
function testUserCanFundInterection() public {
    FundFundMe fundFundMe = new FundFundMe();

    // Fund interaction contract
    vm.deal(address(fundFundMe), SEND_VALUE);

    // USER triggers funding
    vm.prank(USER);
    fundFundMe.fundFundMe(address(fundMe));

    // OWNER withdraws directly (NO script)
    vm.prank(address(this)); // deployer = owner
    fundMe.withdraw();

    // Assert balance cleared
    assertEq(address(fundMe).balance, 0);
}


}
