🏛 DAO-Controlled Contract Overview

This project demonstrates a governance system where all important contract actions are controlled by a DAO (Decentralized Autonomous Organization). Every transaction executed by the DAO must go through a proposal and voting process before being approved and executed.

1) Governance Model

    Governance is based on ERC20 voting tokens.
        ⚠️ Note: Using ERC20 tokens for voting is a simple model and not ideal for advanced governance use cases. Future improvements may involve more robust mechanisms such as quadratic voting, delegation weights, or reputation-based systems.

2) Smart Contracts

    Governor Contract: 0xA1a287E7619ee10BA918eF6215cFF8720AFAEC8E
    Handles proposals, voting, and execution through the Timelock.

    Governor Token Contract: 0xd835e8B971C7D1B65aa3BA15bBb2A3b196d53777
    ERC20 token used for voting power. Token holders can create and vote on DAO proposals.

    Timelock Contract: 0xf8c84672832b3Cb09B31766d844d0b6b78C2105e
    Executes approved proposals after a mandatory delay period, ensuring transparency and allowing members to react before execution.

    Box Contract: 0xE1d8BD0Edc5E49A7047E4c3d854f8CC42fC29A3c
    A simple external contract whose ownership is transferred to the Timelock. It receives function calls from successful DAO proposals.

3) Governance Flow

    Token Delegation
        Token holders mint and delegate their tokens, usually to themselves.
        They can also delegate to other users, giving them voting power on behalf of the token holders.

    Proposal Creation
        A proposal is created in the Governor contract.

        Parameters: target contract to call (Box contract in this scenario), value of ETH, description (usually the reason for the proposal).

        Returns: a proposal ID.

        After creation, there is a voting delay before the proposal becomes active and ready for voting.

    Voting
        Token holders vote on the proposal.

        Parameters: proposal ID (uint256), vote type (uint8), reason (string).

        Voting options: 0 = Against, 1 = For, 2 = Abstain.
            ⚠️ Token holders must delegate their tokens before the proposal is created, because their delegate checkpoint must exist at or before the proposal’s snapshot block. Voting must occur before the voting period ends.

        Proposal thresholds: Normally, a proposal threshold might be 1%. In this scenario, the threshold is set to 0, so any number of votes can create a proposal.

    Queuing in Timelock
        If the proposal passes, it is queued in the Timelock.

        Normally, quorum rules apply. For example, if the quorum is 40 and votes “For” = 30, even if “For” > “Against”, the proposal would fail.

        In this scenario, the quorum is 0, so a proposal passes as long as votes “For” > votes “Against”.

    Execution
        After queue there will be a MIN_DELAY before you can execute proposal, to check MIN_DELAY go to timelock contract there is a call for checking MIN_DELAY
        After queued the transaction will return bytes32 id from the CallScheduled function , copy that id go to timelock contract and check queue state from function "isOperationReady(bytes32 id),..."
        After the delay, the proposal is executed — the Timelock performs the target transaction (e.g., updating the Box contract).