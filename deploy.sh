#!/bin/bash

echo -e "\033[0;32mDeploying updates to GitHub...\033[0m"

# Ensure public submodule is on master branch
cd public || exit 1
git checkout master
git fetch origin
git reset --hard origin/master
cd ..

# Build the project (using Hugo modules for v4 theme)
if ! hugo; then
  echo -e "\033[0;31mERROR: Hugo build failed. Aborting deploy.\033[0m"
  exit 1
fi

# Verify RSS feed was generated
if [ ! -f "public/index.xml" ]; then
  echo -e "\033[0;31mERROR: RSS feed (public/index.xml) was not generated. Aborting deploy.\033[0m"
  exit 1
fi
echo -e "\033[0;32mRSS feed updated successfully.\033[0m"

# Run Pagefind to index the site for search
echo -e "\033[0;32mIndexing site with Pagefind...\033[0m"
if ! npx -y pagefind --site public; then
  echo -e "\033[0;31mERROR: Pagefind indexing failed. Aborting deploy.\033[0m"
  exit 1
fi

# Go To Public folder
cd public || exit 1
# Add changes to git.
git add .

# Commit changes.
msg="rebuilding site `date`"
if [ $# -eq 1 ]
  then msg="$1"
fi
git commit -m "$msg"

# Push source and build repos (force push since this is a generated site).
git push origin master --force

# Come Back up to the Project Root
cd ..

# Commit changes to the main blog repo
echo -e "\033[0;32mCommitting changes to blog repo...\033[0m"
git add .
git commit -m "$msg"
git push origin master
