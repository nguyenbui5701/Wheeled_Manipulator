function [b,receipt]=t003_c2_read_exact_r2(fid,n,pos)
% Exact nonzero bounded read; no sentinel read or EOF exception.
assert(isscalar(fid)&&ismember(fid,fopen('all')),'R2C2:Handle','Invalid or closed file handle');
assert(isscalar(n)&&isfinite(n)&&n==fix(n)&&n>=1&&n<=1048576,'R2C2:Count','Invalid requested count');
assert(isscalar(pos)&&isfinite(pos)&&pos>=0&&pos==fix(pos)&&ftell(fid)==pos,'R2C2:Position','Unexpected starting file position');
[b,count]=fread(fid,n,'*uint8');
[msg,err]=ferror(fid); actual=ftell(fid);
receipt=struct('requested',n,'count',count,'position_before',pos,'position_after',actual,'io_error',err,'io_message',msg);
% On short read retain actual count, position AND native error in failure receipt.
assert(count==n&&numel(b)==n,'R2C2:ShortRead','requested=%d count=%d position=%d io_error=%d message=%s',n,count,actual,err,msg);
assert(err==0,'R2C2:FileRead','requested=%d count=%d position=%d io_error=%d message=%s',n,count,actual,err,msg);
assert(isa(b,'uint8')&&actual==pos+n,'R2C2:Position','requested=%d count=%d position=%d expected=%d',n,count,actual,pos+n);
end
