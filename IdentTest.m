close;
clear;

sim('SysIdentTest.slx',[0 100]);

subplot(211); 
plot(VelCoche.Time, VelCoche.Data);
xlabel('Tiempo (seg)');
ylabel(' Vel. Coche (Km/h)');
axis([0 100 85 95]);

subplot(212); 
plot(Control.Time, Control.Data);
xlabel('Tiempo (seg)');
ylabel(' Obertura acelerador');
axis([0 100 -0.25 0.25]);