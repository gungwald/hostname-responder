This is a client and server pair that allows one to get the hostnames of
systems on a local network. The server is deployed to each system and 
responds with the hostname of that system. The client queries all systems
on the local subnet.

This is one of the things that Avahi does. But this solution actually works,
unlike Avahi.

The main development platform:

Machine:  G3 iMac (slot-loading)
Memory:   192 MB
Disk:     20 GB
Video:    ATI Rage Pro 128

OS:       OpenBSD/macppc 7.8 & 8.0
X Server: X.org 21.1.24
VidDrivr: R128
VidAccel: 2D but not 3D
Win Mgr:  icewm
WM Theme: nIceCDE
Terminal: st
Editors:  nedit (Motif-based) & elvis (no GUI toolkit)
Font:     -*-courier-medium-r-normal--17-*-*-*-*-iso8859-1
WebBrwsr: Dillo 3.3.0
IDE:      N/A
Language: Ada 2005
Compiler: GNAT 16.1.0
BuildSys: make (BSD or GNU) & gnatmake
AI:       N/A

This setup is plenty fast and functional. Most editors and terminals are too
slow because they are built with GUI toolkits like GTK or Qt. Nedit is very
responsive because it is built with Motif which is faster than GTK. It works
a lot like Notepad++ on Windows. Elvis is a vi-like GUI editor which is coded
directly to Xlib, with no GUI toolkit. It is simpler and faster than vim.
As a whole it is a fantastic
distraction-free environment for writing code without AI.

There are implementations
in multiple languages. But, the primary one is currently Ada, the original
memory-safe language that nobody wanted. Now that everyone wants memory safe
languages, they have all forgotten that Ada solved that problem 40 years ago.
All the new languages people are fighting about are superfluous. 

The answer to Rust versus Go is Ada, since 1983.

Please don't waste your time writing a Rust clone because Rust offers nothing
that the current solution doesn't already provide. Ask yourself if you really
care about software engineering, or are you just part of the Rust Cult, and
are therefore redundant and irrelevant?
