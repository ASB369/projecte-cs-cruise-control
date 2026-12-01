%
% plotFleet
%
% assumes the following variables available at 
% workspace after simulation
%   ans.vr
%   ans.v1,ans.v2,ans.v3 
%   ans.p1,ans.p2,ans.p3 
%   ans.EvalVelocidad
%   ans.EvalDistancia

subplot(211); plot(ans.vr.time,(90+ans.vr.data),'k'); hold on
subplot(211); plot(ans.v1.time,ans.v1.data,'r');
subplot(211); plot(ans.v2.time,ans.v2.data,'b'); 
subplot(211); plot(ans.v3.time,ans.v3.data,'g'); 
grid on;
title('Velocity');
legend('Ref', 'Car1', 'Car2', 'Car3');
xlabel('Time (s)');
ylabel('Vel. km/h');
axis([0 tf 75 115]);

subplot(212); 
d12=ans.p1.data-ans.p2.data;
d23=ans.p2.data-ans.p3.data;
subplot(212); plot(ans.p1.time,20*ones(1,length(ans.p1.time)),'k'); hold on 
subplot(212); plot(ans.p1.time,d12,'r'); 
subplot(212); plot(ans.p2.time,d23,'b'); 
grid on;
title('Distance among cars');
legend('Safety Distance', 'Car1<->Car2','Car2<->Car3');
xlabel('Time (s)');
ylabel('Dist. (m)');
axis([0 tf 0 70]);

fprintf(' Fleet speed/distance evaluation metrics \n');
fprintf(' -------------------------------------- \n');

carCrash=0;
if (min(d12) <=0)
    fprintf('Cars 1 & 2 crash ! \n');
    carCrash=1;
end
if (min(d23) <=0)
    fprintf('Cars 2 & 3 crash ! \n');
    carCrash=1;
end

if (carCrash == 0)
    fprintf(' Speed Following    %4.2f\n',ans.EvalVelocidad.data(length(ans.EvalVelocidad.data)));
    fprintf(' Safety Distance    %4.2f\n',ans.EvalDistancia.data(length(ans.EvalDistancia.data)));
end

