const { expect } = require("chai");
const { ethers } = require("hardhat");

describe("VoteBattleV2", function () {
  let vb, owner, voter;

  beforeEach(async function () {
    [owner, voter] = await ethers.getSigners();
    const VB = await ethers.getContractFactory("VoteBattleV2");
    vb = await VB.deploy();
  });

  it("should start with zero proposals", async function () {
    expect(await vb.proposalCount()).to.equal(0);
  });

  it("should create a proposal", async function () {
    await vb.createProposal("Best chain?", ["Celo", "Ethereum"]);
    expect(await vb.proposalCount()).to.equal(1);
  });

  it("should allow voting", async function () {
    await vb.createProposal("Pick one", ["A", "B"]);
    await vb.connect(voter).vote(0, 1);
    expect(await vb.getOptionVotes(0, 1)).to.equal(1);
  });

  it("should reject double voting", async function () {
    await vb.createProposal("Test", ["X", "Y"]);
    await vb.connect(voter).vote(0, 0);
    await expect(vb.connect(voter).vote(0, 1)).to.be.revertedWith("Already voted");
  });

  it("should increment total votes", async function () {
    await vb.createProposal("Test", ["A", "B"]);
    await vb.connect(voter).vote(0, 0);
    expect(await vb.totalVotes()).to.equal(1);
  });

  it("should allow creator to close", async function () {
    await vb.createProposal("Close me", ["A", "B"]);
    await vb.closeProposal(0);
    await expect(vb.connect(voter).vote(0, 0)).to.be.revertedWith("Voting closed");
  });
});
