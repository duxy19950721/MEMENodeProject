// SPDX-License-Identifier: MIT
pragma solidity ^0.8.27;

import {IMetaNodeVesting} from "../interface/IMetaNodeVesting.sol";
import {ReentrancyGuard} from "@openzeppelin/contracts/utils/ReentrancyGuard.sol";
import {UUPSUpgradeable} from "@openzeppelin/contracts-upgradeable/proxy/utils/UUPSUpgradeable.sol";
import {AccessControlUpgradeable} from "@openzeppelin/contracts-upgradeable/access/AccessControlUpgradeable.sol";
import {PausableUpgradeable} from "@openzeppelin/contracts-upgradeable/utils/PausableUpgradeable.sol";

contract MetaNodeVesting is 
            IMetaNodeVesting, 
            ReentrancyGuard, 
            UUPSUpgradeable, 
            AccessControlUpgradeable,
            PausableUpgradeable {

    mapping(address => mapping(address => mapping(uint256 => VestingSchedule))) public vestingSchedules;
    mapping(address => mapping(address => VestingSchedule[])) public vestingSchedulesByBeneficiary;

    string public constant ADMIN_ROLE = "ADMIN_ROLE";
    string public constant OPERATOR_ROLE = "OPERATOR_ROLE";

    function initialize() public initializer {
        // 权限初始化
        _grantRole(keccak256(abi.encodePacked(ADMIN_ROLE)), msg.sender);
        _grantRole(keccak256(abi.encodePacked(OPERATOR_ROLE)), msg.sender);

        // 降级合约初始化
        __Pausable_init();

        // UUPS升级合约初始化
        __UUPSUpgradeable_init();
    }

    function setVestingSchedule(
        address tokenAddress, 
        uint256 scheduleId, 
        uint256 totalAmount, 
        uint256 startTime, 
        uint256 endTime
    ) external {
        VestingSchedule memory schedule = VestingSchedule({
            scheduleId: scheduleId,
            totalAmount: totalAmount,
            startTime: startTime,
            endTime: endTime,
            claimedAmount: 0
        });
        vestingSchedules[tokenAddress][msg.sender][scheduleId] = schedule;
        vestingSchedulesByBeneficiary[tokenAddress][msg.sender].push(schedule);
    }

    /**
     * 领取指定时间表的代币
     * @param tokenAddress ERC20代币地址
     * @param scheduleId 线性时间表ID
     * @return amount 可领取的代币数量
     */
    function claim(
        address tokenAddress, 
        uint256 scheduleId
    ) public nonReentrant returns (uint256 amount)  {
        VestingSchedule memory schedule = vestingSchedules[tokenAddress][msg.sender][scheduleId];
        // 不考虑时间是否在有效期内
        amount = (schedule.totalAmount * (block.timestamp - schedule.startTime) / (schedule.endTime - schedule.startTime)) - schedule.claimedAmount;
        // 记录已发放的数量
        schedule.claimedAmount += amount;
    }

    /**
     * 领取所有时间表的代币
     * @param tokenAddress ERC20代币地址
     * @return amount 可领取的代币数量
     */
    function claimAll(address tokenAddress) external nonReentrant returns (uint256 amount) {
        VestingSchedule[] memory schedules = vestingSchedulesByBeneficiary[tokenAddress][msg.sender];
        for (uint256 i = 0; i < schedules.length; i++) {
            // 逐一领取
            amount += claim(tokenAddress, schedules[i].scheduleId);
        }
    }

    /**
     * 获取时间表的代币可领取数量
     * @param tokenAddress ERC20代币地址
     * @param beneficiary 受益人地址
     * @param scheduleId 线性时间表ID
     * @return amount 可领取的代币数量
     */
    function getClaimableAmount(
        address tokenAddress, 
        address beneficiary,
        uint256 scheduleId
    ) public view returns (uint256 amount) {
        amount = vestingSchedules[tokenAddress][beneficiary][scheduleId].claimedAmount;
    }

    function getTotalVestedAmount(
        address tokenAddress, 
        address beneficiary
    ) external view returns (uint256 amount) {
        VestingSchedule[] memory schedules = vestingSchedulesByBeneficiary[tokenAddress][beneficiary];
        for (uint256 i = 0; i < schedules.length; i++) {
            amount += getClaimableAmount(tokenAddress, beneficiary, schedules[i].scheduleId);
        }
    }

    function getVestingSchedule(
        address tokenAddress,
        address beneficiary,
        uint256 scheduleId
    ) external view returns (VestingSchedule memory schedule) {
        schedule = vestingSchedules[tokenAddress][beneficiary][scheduleId];
    }

    function _authorizeUpgrade(address newImplementation) internal override onlyRole(DEFAULT_ADMIN_ROLE) {
    }
}