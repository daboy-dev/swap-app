// SPDX-License-Identifier: MIT

pragma solidity ^0.8.37;

import {IV2Router02} from "./interfaces/IV2Router02.sol";
import {SwapApp} from "./SwapApp.sol";
import {IERC20} from "@openzeppelin/contracts/token/ERC20/IERC20.sol";
import {SafeERC20} from "@openzeppelin/contracts/token/ERC20/utils/SafeERC20.sol";
import {IFactory} from "./interfaces/IFactory.sol";

contract LiquidityApp {
    using SafeERC20 for IERC20;

    address public V2Router02Address;
    address public UniswapFactoryAddress;
    address public USDT;
    address public DAI;
    SwapApp public swapApp;

    event AddLiquidity(address token0, address token1, uint256 lpTokenAmount);
    event RemoveLiquidity(address token0, address token1, uint256 lpTokenAmount);

    constructor(address V2Router02Address_, address UniswapFactoryAddress_, address USDT_, address DAI_) {
        V2Router02Address = V2Router02Address_;
        UniswapFactoryAddress = UniswapFactoryAddress_;
        USDT = USDT_;
        DAI = DAI_;
        swapApp = new SwapApp(V2Router02Address);
    }

    function addLiquidity(
        uint256 amountIn,
        uint256 amountMinOut,
        address[] memory path_,
        uint256 amountAMin,
        uint256 amountBMin,
        uint256 deadline
    ) external {
        IERC20(USDT).safeTransferFrom(msg.sender, address(this), amountIn);

        IERC20(USDT).approve(address(swapApp), amountIn / 2);
        uint256 swappedAmount = swapApp.swapTokens(amountIn / 2, amountMinOut, path_, address(this), deadline);

        IERC20(USDT).approve(V2Router02Address, amountIn / 2);
        IERC20(DAI).approve(V2Router02Address, swappedAmount);
        (,, uint256 lpTokenAmount) = IV2Router02(V2Router02Address)
            .addLiquidity(USDT, DAI, amountIn / 2, swappedAmount, amountAMin, amountBMin, msg.sender, deadline);

        emit AddLiquidity(USDT, DAI, lpTokenAmount);
    }

    function removeLiquidity(
        uint256 liquidityAmount,
        uint256 amountAMin,
        uint256 amountBMin,
        address to,
        uint256 deadline
    ) external {
        address lpTokenAddress = IFactory(UniswapFactoryAddress).getPair(USDT, DAI);
        IERC20(lpTokenAddress).safeTransferFrom(msg.sender, address(this), liquidityAmount);
        IERC20(lpTokenAddress).approve(V2Router02Address, liquidityAmount);
        IV2Router02(V2Router02Address).removeLiquidity(USDT, DAI, liquidityAmount, amountAMin, amountBMin, to, deadline);

        emit RemoveLiquidity(USDT, DAI, liquidityAmount);
    }
}
