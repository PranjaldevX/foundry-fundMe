// // SPDX-License-Identifier: MIT
// pragma solidity ^0.8.18;

// import {Test} from "forge-std/Test.sol";
// import {FundMe} from "../src/FundMe.sol";

// contract FundMeTest is Test {
//     FundMe fundMe;

//     function setUp() external {
//         fundMe = new FundMe();
//     }

//     function testMinimumDollar5() public {
//         assertEq(fundMe.MINIMUM_USD(), 5e18);
//     }
// }
// SPDX-License-Identifier : MIT
pragma solidity ^0.8.18;

import {Test,console} from "forge-std/Test.sol";
import {FundMe} from "../src/FundMe.sol";
import {DeployFundMe} from "../script/DeployFundMe.s.sol";

contract FundMeTest is Test{  //FundMETest is the owner of this contract ,since it's calling the FundMe function
    // console.log("Hey2");

    FundMe fundMe;
    uint256 constant SEND_VALUE = 5e18;
    address USER = makeAddr("user");
    uint256 constant STARTING_BALANCE = 10e18;


    function setUp() external{
        console.log("Hey"
        );
        DeployFundMe deployFundMe = new DeployFundMe();
        fundMe = deployFundMe.run();
        vm.deal(USER,STARTING_BALANCE);  // Set a starting balance to our fake created account

    }
    function testMinimumDollar5() public{
        assertEq(fundMe.MINIMUM_USD(),5e18);

    }
    function testOwnerIsMessageSender() public view{
        // console.log(fundMe.i_owner());
        // console.log(msg.sender);
        assertEq(fundMe.getOwner(), msg.sender);
    }
    function testPricefeedVersion() public view{
        uint256 version = fundMe.getVersion();
        assertEq(version,4);
    }
    function testFundFailWithoutEth() public {
        vm.expectRevert(); //this line suggest the next line should fail
        fundMe.fund();
    }
    function testFundUpdateFundedDataStructure() public{
        vm.prank(USER);  // prank address is created
        fundMe.fund{value:10e18}();
        // uint256 amountFunded = fundMe.grtAddressToAmountFunded(address(this)); // we usually confuse whome address it to send msg.sender or address(this) to resolve this we create a fake user using makeAddr and use it through out our testing . This is only valid for testing and in forge only.
        uint256 amountFunded = fundMe.grtAddressToAmountFunded(USER);
        assertEq(amountFunded,10e18);

    }
    modifier funded(){
        vm.prank(USER);
        fundMe.fund{value: 5e18}();
        _;
    }
    function testAddsFunderToAraayFunder() public funded {
        
        address currAddress = fundMe.getFunder(0);
        assertEq(currAddress,USER);
    }
    function testOnlyOwnerWithdraw() public funded{
        
        vm.prank(USER);   // for the next transaction accept me the owner , but actually it is not the ownerr
        vm.expectRevert();
        fundMe.withdraw();
        
    }
    function testWithDrawWithSingleFunder() public funded {
        //Arrange
        uint256 startingOwnerBalance = fundMe.getOwner().balance;
        uint256 startingFundMeBalance = address(fundMe).balance;

        // Act

        vm.prank(fundMe.getOwner());
        fundMe.withdraw();

        //Assert
        uint256 endingOwnerBalance = fundMe.getOwner().balance;
        uint256 endingFundMeBalance = address(fundMe).balance;

        assertEq(endingFundMeBalance,0);
        assertEq(startingOwnerBalance + startingFundMeBalance, endingOwnerBalance);


    }
    function testWithDrawWithMultipleFunder() public funded{
        uint160 numberOfFunders = 10;
        // We gonna generate an address with a uint160 b/c An Ethereum address is 160 bits (160/8 = 20 bytes).
        uint160 startingFunderIndex = 1;  //recommended to not start with 0
        for(uint160 i = startingFunderIndex; i<numberOfFunders; ++i ){

            // Arrenge ->

            //1.vm.prank for new address
            //2.vm.deal to set balance to new createl address
            //3.fund karenge

            // notee. Step 1 and 2 can be minimized to a single step by using another cheatcode hoax
            hoax(address(i),SEND_VALUE);
            fundMe.fund{value:SEND_VALUE} ();

        }

        uint256 startingOwnerBalance = fundMe.getOwner().balance;
        uint256 startingFundMeBalance = address(fundMe).balance;

        //Act 

        vm.startPrank(fundMe.getOwner());
        fundMe.withdraw();
        vm.stopPrank();

        //Assert
        assertEq(address(fundMe).balance,0);
        assertEq(startingOwnerBalance + startingFundMeBalance , fundMe.getOwner().balance);

    }
    function testWithDrawWith_cheaper_MultipleFunder() public funded{
        uint160 numberOfFunders = 10;
        // We gonna generate an address with a uint160 b/c An Ethereum address is 160 bits (160/8 = 20 bytes).
        uint160 startingFunderIndex = 1;  //recommended to not start with 0
        for(uint160 i = startingFunderIndex; i<numberOfFunders; ++i ){

            // Arrenge ->

            //1.vm.prank for new address
            //2.vm.deal to set balance to new createl address
            //3.fund karenge

            // notee. Step 1 and 2 can be minimized to a single step by using another cheatcode hoax
            hoax(address(i),SEND_VALUE);
            fundMe.fund{value:SEND_VALUE} ();

        }

        uint256 startingOwnerBalance = fundMe.getOwner().balance;
        uint256 startingFundMeBalance = address(fundMe).balance;

        //Act 

        vm.startPrank(fundMe.getOwner());
        fundMe.cheapWithdraw();
        vm.stopPrank();

        //Assert
        assertEq(address(fundMe).balance,0);
        assertEq(startingOwnerBalance + startingFundMeBalance , fundMe.getOwner().balance);

    }

















}