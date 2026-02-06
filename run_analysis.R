# Step 1: Put data together
train_data <- read.table("UCI HAR Dataset/train/X_train.txt")
test_data <- read.table("UCI HAR Dataset/test/X_test.txt")
all_data <- rbind(train_data, test_data)

# Step 2: Keep only mean and std columns
features <- read.table("UCI HAR Dataset/features.txt")
mean_std_cols <- grep("mean\\(\\)|std\\(\\)", features$V2)
clean_data <- all_data[, mean_std_cols]

# Step 3: Add activity names
train_activities <- read.table("UCI HAR Dataset/train/y_train.txt")
test_activities <- read.table("UCI HAR Dataset/test/y_test.txt")
all_activities <- rbind(train_activities, test_activities)

activity_names <- read.table("UCI HAR Dataset/activity_labels.txt")
all_activities$name <- activity_names$V2[all_activities$V1]
clean_data$Activity <- all_activities$name

# Step 4: Add subject IDs
train_subjects <- read.table("UCI HAR Dataset/train/subject_train.txt")
test_subjects <- read.table("UCI HAR Dataset/test/subject_test.txt")
all_subjects <- rbind(train_subjects, test_subjects)
clean_data$Subject <- all_subjects$V1

# Step 5: Clean up column names
colnames(clean_data)[1:66] <- as.character(features$V2[mean_std_cols])
colnames(clean_data) <- gsub("[()-]", "", colnames(clean_data))
colnames(clean_data) <- gsub("^t", "Time", colnames(clean_data))
colnames(clean_data) <- gsub("^f", "Freq", colnames(clean_data))

# Step 6: Create final tidy data (averages)
library(dplyr)
tidy_data <- clean_data %>%
  group_by(Subject, Activity) %>%
  summarise(across(everything(), mean))

# Save the result
write.table(tidy_data, "tidy_data.txt", row.names = FALSE)
print("Done! Check tidy_data.txt")