//SPDX-License-Identifier: MIT
pragma solidity ^0.8.18;
import {Script} from "forge-std/Script.sol";
import {MyGovernor} from "../src/MyGovernor.sol";
import {GovToken} from "../src/GovToken.sol";
import {TimeLock} from "../src/TimeLock.sol";
import {Box} from "../src/Box.sol";
import {console} from "forge-std/console.sol";
// import {DevOpsTools} from "foundry-devops/src/DevOpsTools.sol";

contract Deploy is Script{
    function run() public returns(MyGovernor, GovToken, TimeLock,Box){
        return Deploying();
    }
    function Deploying() public returns(MyGovernor governor, GovToken govtoken, TimeLock timelock, Box box){
        vm.startBroadcast();
        govtoken = new GovToken();
        timelock = new TimeLock(3600, new address[](0), new address[](0));
        governor = new MyGovernor(govtoken, timelock);
        bytes32 proposerRole = timelock.PROPOSER_ROLE();
        bytes32 executorRole = timelock.EXECUTOR_ROLE();
        bytes32 adminRole = timelock.DEFAULT_ADMIN_ROLE();
        timelock.grantRole(proposerRole, address(governor));
        timelock.grantRole(executorRole, address(0));
        // timelock.revokeRole(adminRole, msg.sender);
        // box = new Box(msg.sender); //the msg.sender will be the deployer contract not ur wallet address so be careful. tips : dont use msg.sender in broadcast
        vm.stopBroadcast();
        return (governor, govtoken, timelock,box);
    }
    function DeployForTesting() public returns(MyGovernor governor, GovToken govtoken, TimeLock timelock, Box box){
        govtoken = new GovToken();
        timelock = new TimeLock(3600, new address[](0), new address[](0));
        governor = new MyGovernor(govtoken, timelock);
        bytes32 proposerRole = timelock.PROPOSER_ROLE();
        bytes32 executorRole = timelock.EXECUTOR_ROLE();
        bytes32 adminRole = timelock.DEFAULT_ADMIN_ROLE();
        timelock.grantRole(proposerRole, address(governor));
        timelock.grantRole(executorRole, address(0));
        timelock.revokeRole(adminRole, msg.sender);
        box = new Box(address(this)); 
        box.transferOwnership(address(timelock)); // the box contract is already deployed and now u calling it so one calling it is actually the deployer contract(address(this)) not the msg.sender 
        return (governor, govtoken, timelock,box);
    }
}
contract DeployBox is Script{
    Box box;
    function run() public{
        vm.startBroadcast();
        box = new Box(0x57099326F00d72E00dc4416FF638136853E5330e);
        vm.stopBroadcast();
    }
}