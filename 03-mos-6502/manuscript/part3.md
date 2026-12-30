# Building it

We have an ALU, and we have a model to check against. Now we'll build the processor, a few instructions at a time, until it can do all of them except those that use the stack. At every stage it's a working processor, and at every stage we'll compare it with the model, wire by wire.
