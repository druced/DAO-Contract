// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import {Script} from "../lib/forge-std/src/Script.sol";
import {console2} from "../lib/forge-std/src/console2.sol";
import {DAOContract} from "../src/DAOContract.s.sol";

contract DeployDAO is Script {
    function run() external {

        uint256 deployerPrivateKey = vm.envUint("PRIVATE_KEY");

        vm.startBroadcast(deployerPrivateKey);

        DAOContract dao = new DAOContract(
            0x477427f5a5Ce81d6FD6279D9bBBF2F2705Fc8851,
            100 * 10 ** 16,
            2 days
        );  

        vm.stopBroadcast();


        console2.log("DAOContract deployed at:", address(dao));
    }
}
