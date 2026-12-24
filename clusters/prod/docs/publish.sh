#!/bin/sh
# Run by git-sync after every new checkout, in the checkout. Points the source's folders in the
# served tree at the checkout's docs/users and docs/developers, and takes away the folder of one it
# does not have, since nginx would list a link that leads nowhere too. The new link is renamed over
# the old one, so a reader sees one or the other. Until then its name starts with a dot, and nginx
# lists no such name. git-sync logs what is printed here.
set -eu

for tab in users developers; do
    mkdir -p "/tree/$tab"
    if [ -d "docs/$tab" ]; then
        ln -sfn "$(pwd)/docs/$tab" "/tree/$tab/.$SOURCE"
        mv -fT "/tree/$tab/.$SOURCE" "/tree/$tab/$SOURCE"
        echo "$tab/$SOURCE is linked to $(pwd)/docs/$tab"
    else
        rm -f "/tree/$tab/$SOURCE"
        echo "$tab/$SOURCE is absent: the checkout has no docs/$tab"
    fi
done

# Last, so that it is there only when all of the above has succeeded. nginx's readiness probe waits
# for the file of every source, also of one that has no docs.
mkdir -p /checkouts/.synced
: > "/checkouts/.synced/$SOURCE"
