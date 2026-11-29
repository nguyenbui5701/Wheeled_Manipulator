function r=t003_fv_metric_record_r2(A,N,i,j)
% Numeric cache adapter only for complete successful stored traces.
if i<0||i>N||j<0||j>4||(i==0&&j~=0), r=[]; return; end
if j==0, q=1+5*i; else, q=1+5*(i-1)+j; end
v=A(:,q);
r=struct('e',v(1:4),'ev',v(5:8),'tau_cmd',v(9:12),'tau_log',v(13:16),'kb',v(17:20),'t',v(21),'weight_norm',v(22),'ok',logical(v(23)));
end
