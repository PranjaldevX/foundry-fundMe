to compile the smart contract use - forge build
to test a single test   forge test --mt testFundUpdateFundedDataStructure(this is functio name which is to be tested) -vv

checkout this command also - forge inspect FundMe storageLayout
constant ans immutable state variables are not stored in Storage b/c they are the part of contract byte code