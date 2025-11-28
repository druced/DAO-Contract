// SPDX-License-Identifier: MIT
pragma solidity ^0.8.30;

import {Ownable} from "../lib/openzeppelin-contracts/contracts/access/Ownable.sol";
import {IERC20} from "../lib/openzeppelin-contracts/contracts/token/ERC20/ERC20.sol";

contract DAOContract is Ownable {


    struct Proposal {
        uint id;
        string description;
        bool executed;
        uint voteCountFor;
        uint voteCountAgainst;
        uint deadline;
    }

    uint public constant QUORUM_PERCENTAGE = 50;

    IERC20 public immutable governanceToken;

    uint public proposalCount;
    uint public minTokensToCreateProposal;
    uint public votingPeriod = 2 days;

    mapping(uint => Proposal) public proposals;
    mapping(uint => mapping(address => bool)) public hasVoted;



    event ProposalCreated(uint id, address creator, string description);
    event Voted (uint id, address voter, bool support, uint amount);
    event ProposalExecuted(uint id);



    constructor(address _governanceToken, uint _minTokensToCreateProposal, uint _votingPeriod) Ownable(msg.sender) {
        require (_governanceToken != address (0), "DAO: govtoken is zero address");
        require (_votingPeriod > 0,"DAO: voting period must be greater than zero");

        governanceToken = IERC20(_governanceToken);
        minTokensToCreateProposal = _minTokensToCreateProposal;
        votingPeriod = _votingPeriod;   

    }



    function createProposal(string memory _description) external onlyOwner {


        require(bytes(_description).length > 0, "Description cannot be empty");
        require(governanceToken.balanceOf(msg.sender) >= minTokensToCreateProposal, "Insufficient tokens");


        proposalCount++;
        uint currentId = proposalCount;


        uint deadline = block.timestamp + votingPeriod;


        proposals[proposalCount] = Proposal({
            id: currentId,
            description: _description,
            executed: false,
            voteCountFor:0,
            voteCountAgainst:0,
            deadline: deadline
        }); 


        emit ProposalCreated(proposalCount, msg.sender, _description);
    }

    function vote(uint _proposalId, bool _support) external {
        Proposal storage proposal = proposals[_proposalId];

        require(_proposalId>0 && _proposalId<=proposalCount, "Invalid ProposalID");
        require(block.timestamp < proposal.deadline, "Proposal is not finished");
        require(!hasVoted[_proposalId] [msg.sender], "User has already voted");

        uint voterBalance = governanceToken.balanceOf(msg.sender);
        require(voterBalance > 0, "Insufficient tokens");

        if (_support){
            proposal.voteCountFor += voterBalance;
            } else {
            proposal.voteCountAgainst += voterBalance;
            }

        hasVoted[_proposalId][msg.sender] = true;

        emit Voted (_proposalId, msg.sender, _support, voterBalance);

        }

    

    function executeProposal(uint _proposalId) external onlyOwner {
        Proposal storage proposal = proposals[_proposalId];
        require(_proposalId>0 && _proposalId<=proposalCount, "Invalid ProposalID");
        require(!proposal.executed, "Proposal is executed");

        uint totalVotes = proposal.voteCountFor + proposal.voteCountAgainst;
        require(totalVotes>0, "no votes");

        uint quorum = (totalVotes * QUORUM_PERCENTAGE) / 100;
        require(proposal.voteCountFor >= quorum, "proposal did not reach quorum");
    

        proposal.executed = true;

        emit ProposalExecuted(_proposalId);
    }

    function getProposal(uint _proposalId) external view returns (Proposal memory) {
        require(_proposalId <= proposalCount, "Proposal does not exist");
        return proposals[_proposalId];
    }
}
