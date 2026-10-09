# SwapApp: intercambio de tokens con Uniswap V2

Contrato que permite intercambiar tokens **ERC-20** a través del router de **Uniswap V2**, construido con [Foundry](https://getfoundry.sh) y [OpenZeppelin](https://openzeppelin.com/contracts).

## Cómo funciona

`SwapApp` actúa de intermediario entre el usuario y Uniswap:

1. El usuario autoriza a `SwapApp` a gastar su token de entrada (`approve`).
2. Llama a `swapTokens`.
3. `SwapApp` recibe los tokens, autoriza al router de Uniswap y ejecuta el intercambio.
4. Los tokens de salida llegan **directamente a la cartera del usuario**.

## El contrato: `SwapApp.sol`

```solidity
function swapTokens(
    uint256 amountIn_,      // cantidad de token de entrada
    uint256 amountOutMin_,  // mínimo aceptable de salida (protección contra slippage)
    address[] memory path_, // ruta: [tokenEntrada, ..., tokenSalida]
    uint256 deadline_       // timestamp límite para ejecutar el swap
) external
```

- **`path_`:** permite swaps directos (`[USDC, WETH]`) o con saltos intermedios (`[USDC, WETH, DAI]`).
- **`amountOutMin_`:** si el precio se mueve en contra y se fuera a recibir menos, la transacción revierte.
- **`deadline_`:** evita que una transacción quede pendiente y se ejecute más tarde a un precio peor.
- **`SafeERC20`:** usa `safeTransferFrom` para soportar tokens que no devuelven `bool` (como USDT).
- **Evento `SwapTokens`:** registra el token de entrada, el de salida y las cantidades.

`src/interfaces/IVRouter02.sol` es la interfaz mínima del router de Uniswap V2 que necesita el contrato.

## Tests

`test/SwapApp.t.sol` despliega `SwapApp` con la dirección del router de Uniswap V2 en Arbitrum One (`0x4752ba5DBc23f44D87826276BF6Fd6b1C372aD24`) y comprueba que queda bien configurado.

El test del swap (`testSwapTokensCorrectly`) está preparado pero todavía vacío. Para probar swaps reales, los tests tienen que ejecutarse sobre un *fork* de la red:

```bash
forge test --fork-url <URL_RPC_ARBITRUM> -vvv
```

## Uso

Requiere [Foundry](https://book.getfoundry.sh/getting-started/installation).

```bash
git clone --recursive https://github.com/Amaia98s/Swapping.git
cd Swapping
forge build
forge test -vvv
```

## Tecnologías

Solidity 0.8.33 · Foundry · OpenZeppelin Contracts (IERC20, SafeERC20) · Uniswap V2
