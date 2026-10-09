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

Los tests se ejecutan sobre un **fork de Arbitrum One**: Foundry copia el estado real de la red en un bloque fijo y lo simula en local. Así se prueba contra el Uniswap V2 real y con liquidez real, pero sin gastar dinero ni enviar transacciones a la red.

`test/SwapApp.t.sol` incluye 5 tests:

- **Despliegue:** `SwapApp` queda configurado con el router de Uniswap V2 en Arbitrum One (`0x4752ba5DBc23f44D87826276BF6Fd6b1C372aD24`).
- **Swap correcto:** un usuario cambia 100 USDC por WETH. Se comprueba que recibe exactamente la cantidad que calcula Uniswap, que se emite el evento `SwapTokens` y que `SwapApp` no se queda con ningún token.
- **Protección contra slippage:** si `amountOutMin` es mayor de lo que se puede obtener, el swap revierte.
- **Deadline:** si la fecha límite ya ha pasado, el swap revierte.
- **Sin approve:** si el usuario no ha autorizado a `SwapApp`, el swap revierte.

## Uso

Requiere [Foundry](https://book.getfoundry.sh/getting-started/installation) y una URL de RPC de Arbitrum One. Puedes conseguir una gratis en [Alchemy](https://www.alchemy.com) o usar la pública `https://arb1.arbitrum.io/rpc`, que es más lenta.

```bash
git clone --recursive https://github.com/Amaia98s/Swapping.git
cd Swapping
```

Crea un archivo `.env` en la raíz del proyecto (ya está en el `.gitignore`, **nunca lo subas**):

```bash
ARBITRUM_RPC_URL=https://arb-mainnet.g.alchemy.com/v2/<TU_CLAVE>
```

Y ejecuta:

```bash
forge build
forge test -vvv
```

Foundry lee el `.env` automáticamente. En GitHub Actions, la URL se guarda como *secret* del repositorio con el mismo nombre.

## Tecnologías

Solidity 0.8.33 · Foundry · OpenZeppelin Contracts (IERC20, SafeERC20) · Uniswap V2
