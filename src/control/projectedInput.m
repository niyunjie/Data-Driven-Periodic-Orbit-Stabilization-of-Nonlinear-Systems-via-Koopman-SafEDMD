function v = projectedInput(z, model, controller)
%PROJECTEDINPUT Fit the nominal state increment with a scalar input.
% Use the first q model rows to match the nominal tangent prediction.
% Minimize ||A_high*z_high + (B0+Btilde*z)*v - B0*v0||_Q^2 + R*(v-v0)^2.
% This unconstrained minimizer is clipped by simulateClosedLoop.
q = model.q;
v0 = controller.Kbase*z(1:q);
b0 = model.B0(1:q,:);
b = b0 + model.Btilde(1:q,:)*z;
high = model.A(1:q,q+1:end)*z(q+1:end,:);
v = (b'*controller.Q*(b0*v0-high) + controller.R*v0) / ...
    (b'*controller.Q*b + controller.R);
end
