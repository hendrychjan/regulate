# regulate

A helper for time-based watch regulation.

### Position-based regulation

Mechanical watches (both automatic and manual hand winding) don't have perfect accuracy, meaning they lose or gain usually a few seconds every day. That means that after some time, you have to manually set the time. There are some risks that come with each time you do that, like general wear and tare of the setting mechanism, for example screwing and unscrewing a screw down crown can damage the threads after some time. Because the accuracy varies based on the position of the watch, you can use that to somewhat regulate the watch just by leaving it overnight in a position that compensates the current offset. For example - your watch is currently running 8 seconds late. If you know that in a face-down position it gains a second every hour, you put it in that position overnight and in the morning your watch is regulated.

## Development

### Commands
To run drift migration (generate database backend):

```
dart run build_runner build
```
