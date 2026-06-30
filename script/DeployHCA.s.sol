// SPDX-License-Identifier: MIT
pragma solidity ^0.8.27;

import "forge-std/Script.sol";
import { HCA } from "src/hca/HCA.sol";
import { HCAFactory } from "src/hca/HCAFactory.sol";
import { HCAModule } from "src/hca-module/HCAModule.sol";
import { OwnableValidator } from "src/hca-module/base/OwnableValidator.sol";
import { IHCAInitDataParser } from "src/hca/interfaces/IHCAInitDataParser.sol";

/// @title DeployHCA
/// @notice Deploys this repo's HCA artifacts — the HCAModule, the HCAFactory, and the HCA account
/// implementation — and registers the implementation on the factory.
/// @dev The HCAFactory was previously owned by ens-contracts-v2, but was removed there in PR #332
/// ("Remove HCA") and now lives in this repo, so this script deploys it directly.
///
/// FOR LOCAL DEVELOPMENT ONLY. This script uses plain `new` (CREATE) deployments, so the resulting
/// addresses depend on the deployer account and nonce and are not reproducible across chains. For
/// production, deploy these contracts through a CREATE2 factory so the HCAModule, HCAFactory, and HCA
/// implementation land at deterministic, chain-independent addresses.
contract DeployHCA is Script {
    address constant ENTRY_POINT = 0x0000000071727De22E5E9d8BAf0edAc6f37da032;
    address constant INTENT_EXECUTOR = 0xbF9b5b917a83f8adaC17B0752846D41D8D7b7E17;

    function run() public {
        vm.startBroadcast();

        // 1. Deploy HCAModule (validator + init data parser)
        HCAModule hcaModule = new HCAModule();

        // 2. Deploy the factory with a zero implementation initially, owned by the broadcaster. The
        //    HCA implementation binds to the factory immutably, so the factory must exist first.
        HCAFactory factory = new HCAFactory(address(0), IHCAInitDataParser(address(hcaModule)), msg.sender);

        // 3. Build template init data to block the implementation from direct use
        OwnableValidator.Owner[] memory templateOwners = new OwnableValidator.Owner[](1);
        templateOwners[0] = OwnableValidator.Owner({ addr: address(1), expiration: type(uint48).max });
        bytes memory validatorInitData = abi.encode(uint256(1), templateOwners);

        // 4. Deploy the HCA implementation bound to the factory
        HCA hcaImpl = new HCA(factory, ENTRY_POINT, address(hcaModule), INTENT_EXECUTOR, validatorInitData);

        // 5. Register the implementation on the factory so new accounts deploy against it
        factory.setImplementation(address(hcaImpl), IHCAInitDataParser(address(hcaModule)));

        vm.stopBroadcast();

        console.log("\n=== HCA Deployment ===");
        console.log("HCAModule:          ", address(hcaModule));
        console.log("HCAFactory:         ", address(factory));
        console.log("HCA (impl):         ", address(hcaImpl));
        console.log("EntryPoint:         ", ENTRY_POINT);
        console.log("IntentExec:         ", INTENT_EXECUTOR);
        console.log("======================\n");
    }
}
