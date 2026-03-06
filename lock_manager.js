const { ethers } = require("hardhat");

async function main() {
  const Locker = await ethers.getContractFactory("LiquidityLocker");
  const locker = await Locker.deploy();
  await locker.waitForDeployment();

  console.log("LiquidityLocker deployed to:", await locker.getAddress());
  
  // Example: Lock for 365 days
  const ONE_YEAR = 365 * 24 * 60 * 60;
  const unlockTime = Math.floor(Date.now() / 1000) + ONE_YEAR;
  
  console.log("Standard lock time configured for:", new Date(unlockTime * 1000).toLocaleString());
}

main().catch((error) => {
  console.error(error);
  process.exitCode = 1;
});
