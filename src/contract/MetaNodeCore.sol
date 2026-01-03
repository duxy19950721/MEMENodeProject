// SPDX-License-Identifier: MIT
pragma solidity ^0.8.27;

import {IMetaNodeCore} from "../interface/IMetaNodeCore.sol";
import {MetaNodeToken} from "../MetaNodeToken.sol";
import {IERC20} from "@openzeppelin/contracts/token/ERC20/IERC20.sol";
import {IMetaNodeVesting} from "../interface/IMetaNodeVesting.sol";

contract MetaNodeCore is IMetaNodeCore {
    
    address public vestingAddress;

    function createToken(address tokenAddress) external returns(bool){
        IMetaNodeCore.VestingAllocation[] memory vestingAllocations = new IMetaNodeCore.VestingAllocation[](3);

        // 3% 归属期 1 天
        vestingAllocations[0] = IMetaNodeCore.VestingAllocation({
            amount: 300,      // 30% (基点)
            duration: 86400    // 1 天 (秒)
        });

        // 5% 归属期 1 周
        vestingAllocations[1] = IMetaNodeCore.VestingAllocation({
            amount: 500,      // 5%
            duration: 604800   // 1 周
        });

        // 2% 立即释放 (无需归属，自动计算)
        // 剩余的 2% 将立即转移
        IMetaNodeCore.CreateTokenParams memory params = IMetaNodeCore.CreateTokenParams({
            tokenAddress: tokenAddress,
            totalMint: 100000000000000000000000000,
            initialBuyPercentage: 1000,  // 10% 初始购买
            vestingAllocations: vestingAllocations
        });

        return _createToken(params);
    }

    // 创建token并且设置时间表的底层函数
    function _createToken(CreateTokenParams memory params) internal returns(bool){
        // 先铸造这么多初始代币
        MetaNodeToken token = MetaNodeToken(params.tokenAddress);
        token.mint(address(this), params.totalMint);

        // 根据基点计算初始购买代币数量
        uint256 initialBuyAmount = params.initialBuyPercentage * params.totalMint / 10000;

        VestingAllocation[] memory vestingAllocations = params.vestingAllocations;
        for (uint256 i = 0; i < vestingAllocations.length; i++) {
            // 计算每个时间表的代币数量
            uint256 amount = vestingAllocations[i].amount * initialBuyAmount / params.initialBuyPercentage;
            // 设置到时间表里
            IMetaNodeVesting(vestingAddress).setVestingSchedule(
                params.tokenAddress, 
                i, 
                vestingAllocations[i].duration, 
                amount, 
                block.timestamp, 
                block.timestamp + vestingAllocations[i].duration
            );
        }
        return true;
    }
}