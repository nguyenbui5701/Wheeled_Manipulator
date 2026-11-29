function fixtures=t003_fixtures(p)
% Exact predeclared IK protocol; no resampling or post-selection.
fixtures=cell(12,1); k=0;
for t=[0,.37,1.2]
    Xd=wmm_reference(t);
    for j=1:4
        phi=.01*(j-2); pM=Xd(3:4)+.01*[j-2;2-j]; pEE=Xd(1:2)+.005*[2-j;j-2];
        v=pEE-pM; pC=pM-p.d*[cos(phi);sin(phi)]; c2=(v'*v-p.l1^2-p.l2^2)/(2*p.l1*p.l2);
        assert(abs(c2)<1,'T003:Fixture','IK infeasible.');
        q2=-acos(c2); q1=atan2(v(2),v(1))-phi-atan2(p.l2*sin(q2),p.l1+p.l2*cos(q2));
        x=[pC;phi;q1;q2;.1*j;-.05*j;.03*j;-.02*j]; m=wmm_matrices(x,p);
        assert(rcond(m.J)>1e-10&&all(abs(m.X-Xd)<wmm_bound(t))&&norm(m.X-[pEE;pM])<=1e-10,'T003:Fixture','Fixture not admitted.');
        k=k+1; fixtures{k}=struct('t',t,'j',j,'x',x,'expected_X',[pEE;pM],'c2',c2);
    end
end
end
