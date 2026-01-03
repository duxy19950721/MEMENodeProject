// SPDX-License-Identifier: MIT
pragma solidity ^0.8.27;

interface IMetaNodeCore {

    struct CreateTokenParams {
        address tokenAddress;
        uint256 totalMint;
        uint256 initialBuyPercentage;
        VestingAllocation[] vestingAllocations;
    }

    struct VestingAllocation {
        uint256 amount; // 基点，百分比 0-10000 = 0%-100%）
        uint256 duration; // 释放周期，单位：秒
    }

    /**
     * 创建代币
     * @return success 是否创建成功
     */
    function createToken(address tokenAddress) external returns(bool);
}