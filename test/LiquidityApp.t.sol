// SPDX-License-Identifier: MIT

pragma solidity ^0.8.37;

import {Test} from "forge-std/Test.sol";
import {SwapApp} from "../src/SwapApp.sol";
import {IERC20} from "@openzeppelin/contracts/token/ERC20/IERC20.sol";
import {LiquidityApp} from "../src/LiquidityApp.sol";
import {IFactory} from "../src/interfaces/IFactory.sol";

contract LiquidityAppTest is Test {
    SwapApp swapApp;
    LiquidityApp liquidityApp;
    address uniswapV2SwapRouterAddress = 0x4752ba5DBc23f44D87826276BF6Fd6b1C372aD24;
    address uniswapV2FactoryAddress = 0xf1D7CC64Fb4452F05c498126312eBE29f30Fbcf9;
    address user = 0x269c0ed438D27e86c3993e7288Bdb09018Aae2a8; // Address with balance in Arbitrum Mainnet
    address USDT = 0xFd086bC7CD5C481DCC9C85ebE478A1C0b69FCbb9; // USDT address in Arbitrum Mainnet
    address DAI = 0xDA10009cBd5D07dd0CeCc66161FC93D7c9000da1; // DAI address in Arbitrum Mainnet

    function setUp() public {
        swapApp = new SwapApp(uniswapV2SwapRouterAddress);
        liquidityApp = new LiquidityApp(uniswapV2SwapRouterAddress, uniswapV2FactoryAddress, USDT, DAI);
    }

    function test_AddLiquidity_EmitsEvent() public {
        vm.startPrank(user);

        uint256 amountIn = 6 * 1e6;
        uint256 amountMinOut = 2 * 1e18;
        address[] memory path = new address[](2);
        path[0] = USDT;
        path[1] = DAI;
        uint256 amountAMin = 0;
        uint256 amountBMin = 0;
        uint256 deadline = block.timestamp + 1 days;

        IERC20(USDT).approve(address(liquidityApp), amountIn);
        liquidityApp.addLiquidity(amountIn, amountMinOut, path, amountAMin, amountBMin, deadline);

        vm.stopPrank();
    }

    function test_RemoveLiquidity_EmitsEvent() public {
        vm.startPrank(user);

        uint256 amountIn = 6 * 1e6;
        uint256 amountMinOut = 2 * 1e18;
        address[] memory path = new address[](2);
        path[0] = USDT;
        path[1] = DAI;
        uint256 amountAMin = 0;
        uint256 amountBMin = 0;
        uint256 deadline = block.timestamp + 1 days;

        address lpToken = IFactory(uniswapV2FactoryAddress).getPair(USDT, DAI);
        uint256 lpBefore = IERC20(lpToken).balanceOf(user);

        IERC20(USDT).approve(address(liquidityApp), amountIn);
        liquidityApp.addLiquidity(amountIn, amountMinOut, path, amountAMin, amountBMin, deadline);

        uint256 lpAmount = IERC20(lpToken).balanceOf(user) - lpBefore;
        uint256 usdtBefore = IERC20(USDT).balanceOf(user);
        uint256 daiBefore = IERC20(DAI).balanceOf(user);

        IERC20(lpToken).approve(address(liquidityApp), lpAmount);

        vm.expectEmit(false, false, false, false, address(liquidityApp));
        emit LiquidityApp.RemoveLiquidity(USDT, DAI, lpAmount);
        liquidityApp.removeLiquidity(lpAmount, amountAMin, amountBMin, user, deadline);

        assertEq(IERC20(lpToken).balanceOf(user), lpBefore);
        assertGt(IERC20(USDT).balanceOf(user), usdtBefore);
        assertGt(IERC20(DAI).balanceOf(user), daiBefore);

        vm.stopPrank();
    }
}
