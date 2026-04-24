// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

contract VoteBattleV2 {
    address public owner;
    uint256 public proposalCount;
    uint256 public totalVotes;

    struct Proposal {
        string title;
        address creator;
        string[] options;
        uint256 createdAt;
        bool closed;
    }

    mapping(uint256 => Proposal) public proposals;
    mapping(uint256 => mapping(uint256 => uint256)) public optionVotes;
    mapping(uint256 => mapping(address => bool)) public hasVoted;
    mapping(address => uint256) public userVoteCount;

    event ProposalCreated(uint256 indexed id, address indexed creator, string title);
    event Voted(uint256 indexed proposalId, address indexed voter, uint256 optionIndex);
    event ProposalClosed(uint256 indexed id);

    modifier onlyOwner() { require(msg.sender == owner, "Not authorized"); _; }

    constructor() { owner = msg.sender; }

    function createProposal(string memory title, string[] memory options) external returns (uint256) {
        require(options.length >= 2 && options.length <= 10, "Invalid options count");
        uint256 id = proposalCount++;
        proposals[id].title = title;
        proposals[id].creator = msg.sender;
        proposals[id].options = options;
        proposals[id].createdAt = block.number;
        emit ProposalCreated(id, msg.sender, title);
        return id;
    }

    function vote(uint256 proposalId, uint256 optionIndex) external {
        require(proposalId < proposalCount, "Proposal not found");
        require(!proposals[proposalId].closed, "Voting closed");
        require(!hasVoted[proposalId][msg.sender], "Already voted");
        require(optionIndex < proposals[proposalId].options.length, "Invalid option");

        hasVoted[proposalId][msg.sender] = true;
        optionVotes[proposalId][optionIndex]++;
        userVoteCount[msg.sender]++;
        totalVotes++;
        emit Voted(proposalId, msg.sender, optionIndex);
    }

    function closeProposal(uint256 proposalId) external {
        require(proposals[proposalId].creator == msg.sender, "Not creator");
        proposals[proposalId].closed = true;
        emit ProposalClosed(proposalId);
    }

    function getOptionVotes(uint256 proposalId, uint256 optionIndex) external view returns (uint256) {
        return optionVotes[proposalId][optionIndex];
    }
}
