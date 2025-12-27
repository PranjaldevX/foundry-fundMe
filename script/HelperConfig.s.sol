//SPDX-License-Identifier : MIT
// By suing HelperConfig.s.sol we can deploy our contract to either mainnet , test net or custom temporary net
pragma solidity ^0.8.18;

import{Script} from "forge-std/Script.sol";
import{MockV3Aggregator} from "../test/mocks/MockV3Aggregator.sol";

contract HelperConfig is Script {
    uint8 public constant DECIMAL = 8;
    int256 public constant INITIAL_PRICE = 200e18;
    //if we are on Anvil we deploy Mock
    //Otherwise , grab the existing addresses from the live network

    NetworkConfig public activeNetworkConfig;
    struct NetworkConfig{
        address priceFeed;  //ETH/USD price feed address
    }
    constructor(){
        if(block.chainid == 11155111){
            activeNetworkConfig = getSepoliaEthConfig();
        }else if(block.chainid == 1){
            activeNetworkConfig = getETHMainNetConfig();
        }
        else{
            activeNetworkConfig = getOrCreateAnvilEthConfig();
        }
    }
    function getSepoliaEthConfig() public pure returns (NetworkConfig memory){
        NetworkConfig memory sepoliaConfig = NetworkConfig({
            priceFeed: 0x694AA1769357215DE4FAC081bf1f309aDC325306
        });
        return sepoliaConfig;
}
    // Lst's work with Ethereum MainNet
    function getETHMainNetConfig() public pure returns (NetworkConfig memory){
        NetworkConfig memory ethMainNet = NetworkConfig({
            priceFeed: 0x5147eA642CAEF7BD9c1265AadcA78f997AbB9649
        });
        return ethMainNet;
}

    function getOrCreateAnvilEthConfig() public  returns (NetworkConfig memory){
       // priceFeed address milega yaha se ,yaha hum apna custom mock contract deploy karenge
       //1. Deploy the mock
       //2. Return the mock address

       //Ant thing written before startBrodcast doesn't consume gas
       if (activeNetworkConfig.priceFeed != address(0)){
        return activeNetworkConfig;
       }
       vm.startBroadcast();
       MockV3Aggregator mockV3Aggregator = new MockV3Aggregator(DECIMAL, INITIAL_PRICE);  
       vm.stopBroadcast();
       NetworkConfig memory anvilConfig = NetworkConfig({
        priceFeed: address(mockV3Aggregator)
       });
       return anvilConfig;
}
}