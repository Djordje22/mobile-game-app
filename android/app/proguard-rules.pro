# The ads SDK brings Room 2.2.5, which creates its database by reflection. Its
# own rule keeps the class but not the constructor, so R8 removed that and the
# game crashed on start.
-keep class * extends androidx.room.RoomDatabase { <init>(); }
