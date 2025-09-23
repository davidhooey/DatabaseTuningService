/* Replace the value of @handle with the sql handle or the plan handle to remove */
declare @handle varbinary(64) = 0x020000001f099d31fcd13a99fb66e26c16bfb2bb594bda60;

dbcc freeproccache(@handle);
