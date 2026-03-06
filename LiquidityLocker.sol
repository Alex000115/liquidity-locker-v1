// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "@openzeppelin/contracts/token/ERC20/IERC20.sol";
import "@openzeppelin/contracts/token/ERC20/utils/SafeERC20.sol";
import "@openzeppelin/contracts/access/Ownable.sol";
import "@openzeppelin/contracts/utils/ReentrancyGuard.sol";

/**
 * @title LiquidityLocker
 * @dev Securely locks LP tokens for a specified duration.
 */
contract LiquidityLocker is Ownable, ReentrancyGuard {
    using SafeERC20 for IERC20;

    struct Lock {
        uint256 id;
        address lpToken;
        uint256 amount;
        uint256 unlockTimestamp;
        bool withdrawn;
    }

    uint256 public nextLockId;
    mapping(address => uint256[]) public userLockIds;
    mapping(uint256 => Lock) public locks;

    event Locked(address indexed user, address indexed lpToken, uint256 amount, uint256 unlockTimestamp, uint256 lockId);
    event Withdrawn(address indexed user, uint256 amount, uint256 lockId);

    constructor() Ownable(msg.sender) {}

    /**
     * @dev Locks a specified amount of LP tokens until the unlock timestamp.
     */
    function lockLiquidity(
        address _lpToken,
        uint256 _amount,
        uint256 _unlockTimestamp
    ) external nonReentrant returns (uint256) {
        require(_amount > 0, "Amount must be > 0");
        require(_unlockTimestamp > block.timestamp, "Timestamp must be in the future");

        IERC20(_lpToken).safeTransferFrom(msg.sender, address(this), _amount);

        uint256 lockId = nextLockId++;
        locks[lockId] = Lock({
            id: lockId,
            lpToken: _lpToken,
            amount: _amount,
            unlockTimestamp: _unlockTimestamp,
            withdrawn: false
        });

        userLockIds[msg.sender].push(lockId);

        emit Locked(msg.sender, _lpToken, _amount, _unlockTimestamp, lockId);
        return lockId;
    }

    /**
     * @dev Withdraws tokens after the lock period has expired.
     */
    function withdraw(uint256 _lockId) external nonReentrant {
        Lock storage userLock = locks[_lockId];
        require(!userLock.withdrawn, "Already withdrawn");
        require(block.timestamp >= userLock.unlockTimestamp, "Tokens are still locked");
        
        // Verify ownership (simplified for this repo structure)
        bool isOwner = false;
        uint256[] memory ids = userLockIds[msg.sender];
        for(uint i = 0; i < ids.length; i++) {
            if(ids[i] == _lockId) {
                isOwner = true;
                break;
            }
        }
        require(isOwner, "Not the lock owner");

        userLock.withdrawn = true;
        IERC20(userLock.lpToken).safeTransfer(msg.sender, userLock.amount);

        emit Withdrawn(msg.sender, userLock.amount, _lockId);
    }

    function getUserLockCount(address _user) external view returns (uint256) {
        return userLockIds[_user].length;
    }
}
