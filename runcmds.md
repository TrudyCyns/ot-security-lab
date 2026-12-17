# Commands in this Project

1. **Build the project:** `~/.venvs/pio/bin/pio run -t upload`
2. **Monitor the board:** `~/.venvs/pio/bin/pio device monitor`
3. **Run script 10 times alternating between on and off:** `for i in 1 2 3 4 5; do ~/.venvs/otlab/bin/python ~/ot-lab/attacks/attack.py on; ~/.venvs/otlab/bin/python ~/ot-lab/attacks/attack.py off; sleep 2; done`
4. **Run python script to turn coil on or off:** `~/.venvs/otlab/bin/python ~/ot-lab/attacks/attack.py on`
5. **Add secondary IP to laptop on the hostspot interface:** `sudo ip addr add 10.149.245.250/24 dev wlp0s20f3`. Note that this IP is gone on reboot.
6. **Run any python script in /attacks:** `~/.venvs/otlab/bin/python ~/ot-lab/attacks/<pyfile>`
