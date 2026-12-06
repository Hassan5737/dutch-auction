-include .env

.PHONY: deploy verify

deploy:
	forge create src/DutchAuction.sol:DutchAuction \
	--account hassanAccount \
	--rpc-url $(RPC_URL) \
	--broadcast \
	--constructor-args \
	$(STARTING_PRICE) \
	$(DISCOUNT_RATE) \
	$(NFT_ADDRESS) \
	$(NFT_ID)

verify:
	forge verify-contract \
	$(CONTRACT_ADDRESS) \
	src/DutchAuction.sol:DutchAuction \
	--chain sepolia \
	--etherscan-api-key $(ETHERSCAN_API_KEY) \
	--constructor-args $$(cast abi-encode "constructor(uint256,uint256,address,uint256)" \
	$(STARTING_PRICE) \
	$(DISCOUNT_RATE) \
	$(NFT_ADDRESS) \
	$(NFT_ID)) \
	--watch