### October 2026
# Mongol Block Toys

<blockquote class="bluesky-embed" data-bluesky-uri="at://did:plc:a66hnhcr6waofv7umsqr6263/app.bsky.feed.post/3mxgeayqvts2z" data-bluesky-cid="bafyreida2anx5aal2qrrx2jbov7o3mpn6n6nfuxtx4ttez343zddj4giei" data-bluesky-embed-color-mode="system"><p lang="en">Pure OpenSCAD one-day project: I made these chunky blocks for learning the letters in the Mongolian script. There are a lot more glyphs than just these ones, so I want to make a little Python wrapper for an OpenSCAD command-line call next. Many more glyphs to generate, but it&#x27;s mostly automated!<br><br><a href="https://bsky.app/profile/did:plc:a66hnhcr6waofv7umsqr6263/post/3mxgeayqvts2z?ref_src=embed">[image or embed]</a></p>&mdash; Sam Ettinger (<a href="https://bsky.app/profile/did:plc:a66hnhcr6waofv7umsqr6263?ref_src=embed">@settinger.net</a>) <a href="https://bsky.app/profile/did:plc:a66hnhcr6waofv7umsqr6263/post/3mxgeayqvts2z?ref_src=embed">October 8, 2026 at 11:35 PM</a></blockquote>

This was a one-day project, it is far from perfect. The python script `mongol_blockstomake.py` uses the [subprocess module](https://docs.python.org/3/library/subprocess.html) to call OpenSCAD via its command-line interface. It requires a new enough version of [OpenSCAD nightly](https://openscad.org/downloads.html#snapshots)<sup>[1]</sup> that it supports the `unicode-identifiers` and `object-function` flags. It will generate STL files in a folder marked `out`. I think at the moment it's configured to generate the STLs for the fridge-magnet version of the print; there is a trivial change to make on some lines of the python script in order to generate the snap-together prints instead.

I tried to cover the whole of clear script used for the Mongolian language. I did not try to include characters unique to Manchu, Todo, Galik, Xibe, &c., but there is no technical reason why those could not be added.

The outcome of this script will vary depending on the shaping rules of your particular Mongol font. I have not verified this, but I think Mongolian Baiti v5.53 (which comes with Windows 10) and Mongolian Baiti v5.54 (which was only distributed in a Windows 11 update) will have different results on at least three characters. "Font updates introduce breaking changes" is one of the reasons I'm so fascinated by digital Mongolian.

I manually specified the locations of the "bridges" for glyphs like [sha](https://en.wikipedia.org/wiki/Sha_(Mongolic)) that have extra dots, so if you change the font you may also need to change the bridge locations.

<sup>[1]</sup> ...Or the release candidates that came out between when I made this project and when I wrote this readme
