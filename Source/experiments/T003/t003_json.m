function t003_json(file,data)
fid=fopen(file,'w','n','UTF-8'); assert(fid>=0,'T003:IO','Cannot write %s',file);
c=onCleanup(@()fclose(fid));
fprintf(fid,'%s\n',jsonencode(data,'PrettyPrint',true));
end
