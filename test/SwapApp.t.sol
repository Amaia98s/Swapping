//SPDX-License-Identifier: MIT

pragma solidity 0.8.33;

import "forge-std/Test.sol";
import "../src/SwapApp.sol";

interface IVRouter02Quote {
    function getAmountsOut(uint256 amountIn, address[] calldata path) external view returns (uint256[] memory amounts);
}

contract SwapAppTest is Test {
    SwapApp app;
    address uniswapV2SwapRouterAddress = 0x4752ba5DBc23f44D87826276BF6Fd6b1C372aD24;
    address USDC = 0xaf88d065e77c8cC2239327C5EDb3A432268e5831; // USDC nativo en Arbitrum One
    address WETH = 0x82aF49447D8a07e3bd95BD0d56f35241523fBab1; // WETH en Arbitrum One
    address user = vm.addr(1);

    // Bloque fijo para que los tests den siempre el mismo resultado
    uint256 forkBlock = 513228000;
    uint256 amountIn = 100 * 1e6; // 100 USDC (6 decimales)

    event SwapTokens(address tokenIn, address tokenOut, uint256 amountIn, uint256 amountOut);

    function setUp() public {
        vm.createSelectFork(vm.envString("ARBITRUM_RPC_URL"), forkBlock);
        app = new SwapApp(uniswapV2SwapRouterAddress);
        deal(USDC, user, amountIn);
    }

    function _path() internal view returns (address[] memory path_) {
        path_ = new address[](2);
        path_[0] = USDC;
        path_[1] = WETH;
    }

    function testHasBeenDeployedCorrectly() public view {
        assert(app.V2Router02Address() == uniswapV2SwapRouterAddress);
    }

    function testSwapTokensCorrectly() public {
        address[] memory path_ = _path();
        uint256 expectedOut = IVRouter02Quote(uniswapV2SwapRouterAddress).getAmountsOut(amountIn, path_)[1];
        uint256 wethBefore = IERC20(WETH).balanceOf(user);

        vm.startPrank(user);
        IERC20(USDC).approve(address(app), amountIn);

        vm.expectEmit(address(app));
        emit SwapTokens(USDC, WETH, amountIn, expectedOut);
        app.swapTokens(amountIn, expectedOut, path_, block.timestamp + 1 hours);
        vm.stopPrank();

        assertEq(IERC20(USDC).balanceOf(user), 0);
        assertEq(IERC20(WETH).balanceOf(user) - wethBefore, expectedOut);
        assertGt(expectedOut, 0);
        // SwapApp no se queda con ningún token
        assertEq(IERC20(USDC).balanceOf(address(app)), 0);
        assertEq(IERC20(WETH).balanceOf(address(app)), 0);
    }

    function testSwapRevertsIfAmountOutMinTooHigh() public {
        address[] memory path_ = _path();
        uint256 expectedOut = IVRouter02Quote(uniswapV2SwapRouterAddress).getAmountsOut(amountIn, path_)[1];

        vm.startPrank(user);
        IERC20(USDC).approve(address(app), amountIn);

        vm.expectRevert("UniswapV2Router: INSUFFICIENT_OUTPUT_AMOUNT");
        app.swapTokens(amountIn, expectedOut + 1, path_, block.timestamp + 1 hours);
        vm.stopPrank();
    }

    function testSwapRevertsIfDeadlineExpired() public {
        address[] memory path_ = _path();

        vm.startPrank(user);
        IERC20(USDC).approve(address(app), amountIn);

        vm.expectRevert("UniswapV2Router: EXPIRED");
        app.swapTokens(amountIn, 0, path_, block.timestamp - 1);
        vm.stopPrank();
    }

    function testSwapRevertsWithoutApproval() public {
        address[] memory path_ = _path();

        vm.startPrank(user);
        vm.expectRevert();
        app.swapTokens(amountIn, 0, path_, block.timestamp + 1 hours);
        vm.stopPrank();
    }
}
