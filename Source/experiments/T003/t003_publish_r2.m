function t003_publish_r2(tmp,dst)
% Close caller's file, fsync data, atomic same-volume move. Fail closed.
assert(isfile(tmp)&&~isfile(dst)&&~isfolder(dst));
assert(strcmpi(fileparts(tmp),fileparts(dst)));
f=java.io.RandomAccessFile(tmp,'rw'); c=onCleanup(@()f.close());
fd=f.getFD(); fd.sync(); clear c
opts=javaArray('java.nio.file.CopyOption',1); opts(1)=java.nio.file.StandardCopyOption.ATOMIC_MOVE;
java.nio.file.Files.move(java.io.File(tmp).toPath(),java.io.File(dst).toPath(),opts);
% Directory fsync not guaranteed by MATLAB/Java on Windows; reader validates journal prefix.
end
