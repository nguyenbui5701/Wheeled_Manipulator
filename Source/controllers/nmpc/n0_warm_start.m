function z=n0_warm_start(previous)
% previous is empty or the previous independently accepted 80-vector.
if isempty(previous), z=zeros(80,1); return; end
assert(isnumeric(previous)&&isreal(previous)&&isequal(size(previous),[80 1])&&all(isfinite(previous))&&all(abs(previous)<=60),'N0:WarmStart','Invalid accepted solution');
U=reshape(previous,4,20); z=reshape([U(:,2:end) U(:,end)],80,1);
end
