%
% plotCar
%
% assumes the following variables available at 
% workspace after simulation
%   ans.vr
%   ans.v
%   ans.u
%   ans.SpeedEvaluation
%   ans.Consum
%   ans.Smoothness

subplot(211); plot(ans.vr.time,(90+ans.vr.data),'k'); hold on
subplot(211); plot(ans.v.time,ans.v.data,'r');  
title('Velocity');
legend('Ref', 'Car');
axis([0 tf 75 115]);

subplot(212); plot(ans.u.time,ans.u.data,'k'); 
title('Control');
axis([0 tf -4 4]);

clc;
fprintf(' CAR speed following evaluation metrics \n');
fprintf(' -------------------------------------- \n');
fprintf(' Speed Following    %4.2f\n',ans.SpeedEvaluation.data(length(ans.SpeedEvaluation.data)));
fprintf(' Energy Consumption %4.2f\n',ans.Consum.data(length(ans.Consum.data)));
fprintf(' Smoothness         %4.2f\n',ans.Smoothness.data(length(ans.Smoothness.data)));
