// SPDX-License-Identifier: MIT

pragma solidity ^0.8.18;

import {Test,console} from "forge-std/Test.sol";
import {MyGovernor} from "../src/MyGovernor.sol";
import {Box} from "../src/Box.sol";
import {GovToken} from "../src/GovToken.sol";
import {TimeLock} from "../src/TimeLock.sol";
import {Deploy} from "../script/Deploy.s.sol";

contract MyGovernorTest is Test {
    MyGovernor public governor;
    GovToken public govtoken;
    TimeLock public timelock;
    Deploy public deployer;
    Box public box;

    address public USER = makeAddr("user");
    address public OTHER_USER = makeAddr("other_user");
    uint256 public constant INITIAL_SUPPLY = 100 ether;

    uint256 public constant MIN_DELAY = 3600; // 1 hour ( a time delay for users to exit after they voted if they dont like a proposal)
    uint256 public constant VOTING_DELAY = 5; // how many blocks till a vote is active
    uint256 public constant VOTING_PERIOD = 300; // how many blocks a vote is active

    address[] public proposers;
    address[] public executors;
    uint256[] values;
    bytes[] calldatas;
    address[] targets;

    function setUp() public {
        deployer = new Deploy();
        (governor,govtoken,timelock,box) = deployer.DeployForTesting();  
        govtoken.mint(USER, INITIAL_SUPPLY);
        vm.startPrank(USER);
        govtoken.delegate(USER);
        vm.roll(block.number + 5);
        console.log("Users address:", address(USER));
        uint256 votes = govtoken.getVotes(USER);
        uint256 block1 = block.number;
        console.log("block at setup:", block1);
        console.log("USER votes at setup:", votes);

        // bytes32 proposerRole = timelock.PROPOSER_ROLE();
        // bytes32 executorRole = timelock.EXECUTOR_ROLE();
        // bytes32 adminRole = timelock.DEFAULT_ADMIN_ROLE();

        // timelock.grantRole(proposerRole, address(governor));
        // timelock.grantRole(executorRole, address(0));
        // timelock.revokeRole(adminRole,USER);
        // box = new Box(address(USER));
        // box.transferOwnership(address(timelock));
        vm.stopPrank();
    }
    function testCanUpdateBoxWithoutGovernance() public {
        vm.prank(USER);
        vm.expectRevert();
        box.store(42);
    }
    function testGovernanceUpdatesBox() public {
        uint256 valueToStore = 888;
        string memory description = "Store 888 in the Box!";
        bytes memory encodedfunctioncall = abi.encodeWithSignature("store(uint256)", valueToStore);
        values.push(0);
        calldatas.push(encodedfunctioncall);
        targets.push(address(box));

        //1.propose to dao
        uint256 blockbeforePropose = block.number;
        console.log("block before propose:", blockbeforePropose);
        uint256 proposalId = governor.propose(targets, values, calldatas, description);
        uint48 votestart = governor.returnproposal(proposalId).voteStart;
        console.log("Vote start block:", votestart);
        // view the state
        console.log("Proposal State after propose:", uint256(governor.state(proposalId))); // 

        vm.roll(block.number + VOTING_DELAY + 1); // increase block by 1
        console.log("Proposal State after roll voting_delay block:", uint256(governor.state(proposalId))); // 

        //2.vote
        uint8 voteway = 1; // 0 = against, 1 = for, 2 = abstain
        string memory reason = "I like this proposal";
        uint256 votes = govtoken.getVotes(USER);
        console.log("USER votes before castting fucking votes", votes);
        vm.roll(block.number + 2); // testing
        uint256 block2 = block.number;
        console.log("block before voting:", block2);
        vm.prank(USER);
        governor.castVoteWithReason(proposalId, voteway, reason);
        uint256 block3 = block.number;
        console.log("block after voting:", block3);
        console.log("Proposal State after voted:", uint256(governor.state(proposalId)));

        vm.roll(block.number + VOTING_PERIOD + 1);

        //3 queue the TX
        uint256 block5 = block.number;
        console.log("block before queue(after roll voting period):", block5);
        console.log("Proposal State before queue:", uint256(governor.state(proposalId)));

        bytes32 descriptionHash = keccak256(abi.encodePacked(description));
        governor.queue(targets, values, calldatas, descriptionHash);

        vm.warp(block.timestamp + MIN_DELAY + 1);

        //4. execute the TX
        governor.execute(targets, values, calldatas, descriptionHash);

        assert(box.getNumber() == valueToStore);

    }
    function testUserLoseAllVoteAfterTransferingAllTokenToOtherUser()public{
        uint256 valueToStore = 888;
        string memory description = "Store 888 in the Box!";
        bytes memory encodedfunctioncall = abi.encodeWithSignature("store(uint256)", valueToStore);
        values.push(0);
        calldatas.push(encodedfunctioncall);
        targets.push(address(box));

        //1.propose to dao
        uint256 proposalId = governor.propose(targets, values, calldatas, description);
        vm.roll(block.number + VOTING_DELAY + 1); // increase block by 1

        //transfer all token to OTHER_USER
        vm.prank(USER);
        govtoken.transfer(OTHER_USER, INITIAL_SUPPLY);

        //2.check votes of USER and OTHER_USER
        uint256 userVotes = govtoken.getVotes(USER);
        vm.prank(OTHER_USER);
        govtoken.delegate(OTHER_USER);
        uint256 otherUserVotes = govtoken.getVotes(OTHER_USER);
        console.log("USER votes after transferring all token:", userVotes);
        console.log("OTHER_USER votes after receiving all token:", otherUserVotes);
        assertEq(userVotes,0);
        assertEq(otherUserVotes,INITIAL_SUPPLY);

    }
    
}