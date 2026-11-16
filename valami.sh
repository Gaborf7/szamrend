#!/bin/bash
# Assign a value to a variable
name="World"
echo "Hello, $name!"
echo "pwd:"
pwd
echo "ls -la:"
ls -la
echo "history"
history

# Navigate to the repository root directory
cd "/afs/inf.elte.hu/user/x/xt/xtlpk5/Asztal/github"

# Stage all changes
git add .

# Check if there are actually changes to commit
if git diff-index --quiet HEAD --; then
    echo "No changes to commit."
else
    # Commit with a timestamp message
    git commit -m "Auto-update by bash script: $(date)"
    
    # Push to remote repository
    git push
    echo "Repository successfully updated!"
fi

echo "es egyebkent 9 perc maradt, jo igaz semmit nem csinaltunk, de mittomen legyen vege adok valami hazit probald ki a gitet, csak ugy miert ne najo csao"