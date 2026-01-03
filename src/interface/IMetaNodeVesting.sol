// SPDX-License-Identifier: MIT
pragma solidity ^0.8.27;

interface IMetaNodeVesting {

    struct VestingSchedule {
        uint256 scheduleId;     // 时间表ID
        uint256 totalAmount;    // 该计划锁定的代币总额
        uint256 startTime;      // 开始释放的时间戳（通常是开盘时间）
        uint256 endTime;        // 释放结束的时间戳（startTime + duration）
        uint256 claimedAmount;  // 用户已经领走了多少代币
    }

    // ========================== 设置相关 ==========================
    function setVestingSchedule(
        address tokenAddress, 
        uint256 scheduleId, 
        uint256 totalAmount, 
        uint256 startTime, 
        uint256 endTime
    ) external;

    // ========================== 领取相关 ==========================
    /**
     * 领取指定时间表的代币
     * @param tokenAddress ERC20代币地址
     * @param scheduleId 线性时间表ID
     * @return amount 可领取的代币数量
     */
    function claim(address tokenAddress, uint256 scheduleId) external returns (uint256 amount);

    /**
     * 领取所有时间表的代币
     * @param tokenAddress ERC20代币地址
     * @return amount 可领取的代币数量
     */
    function claimAll(address tokenAddress) external returns (uint256 amount);


    // ========================== 查询相关 ==========================
    /**
     * 获取指定时间表的代币可领取数量
     * @param tokenAddress ERC20代币地址
     * @param beneficiary 受益人地址
     * @param scheduleId 线性时间表ID
     * @return amount 可领取的代币数量
     */
    function getClaimableAmount(address tokenAddress, address beneficiary,uint256 scheduleId) external view returns (uint256 amount);

    /**
     * 获取总归属信息
     * @param tokenAddress ERC20代币地址
     * @param beneficiary 受益人地址
     * @return amount 总可领取的代币数量
     */
    function getTotalVestedAmount(address tokenAddress, address beneficiary) external view returns (uint256 amount);

    /**
     * 获取指定时间表的归属信息
     * @param tokenAddress ERC20代币地址
     * @param beneficiary 受益人地址
     * @param scheduleId 线性时间表ID
     * @return schedule 归属信息
     */
    function getVestingSchedule(address tokenAddress, address beneficiary,uint256 scheduleId) external view returns (VestingSchedule memory schedule);
}