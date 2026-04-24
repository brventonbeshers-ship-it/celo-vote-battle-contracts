const { ethers } = require("hardhat");

async function main() {
  console.log("Deploying VoteBattleV2...");
  const Contract = await ethers.getContractFactory("VoteBattleV2");
  const contract = await Contract.deploy();
  await contract.waitForDeployment();
  console.log("VoteBattleV2 deployed to:", await contract.getAddress());
}

main().catch((error) => {
  console.error(error);
  process.exitCode = 1;
});
