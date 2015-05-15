// GET AERODYNAMIC FORCE COEFFICIENTS
void aerodata(IntermediateState alpha, IntermediateState phi,
        IntermediateState Re, IntermediateState p, IntermediateState q,
        IntermediateState r, const double l, IntermediateState V,
        IntermediateState& C_A,
        IntermediateState& C_SF, IntermediateState& C_N,
        IntermediateState& C_L, IntermediateState& C_M,
        IntermediateState& C_SM) {
    IntermediateState Ca, Cn, Cn1, Cnr, Csf1, Cl, Clp, Clphi, Csm1, Csm2,
            Cm, Cmq, Cm0, Cm1;
    IntermediateState c_a, s_a, s_2a, c_2p, s_2p;
    
    // Get coefficient components
    Ca = 5.9867*exp(-252540/(Re*Re)) - 6.4864;
    Cn = 141.1667*exp((-(Re+413.896)/1262.2)*(-(Re+413.896)/1262.2)) + 7.759;
    Cn1 = 32.6455*exp((-(Re+1258.5)/926.2815)*(-(Re+1258.5)/926.2815))
        + 0.8251;
    Cnr = -10.5771*exp((-(Re+681.3751)/931.9138)*(-(Re+681.3751)/931.9138))
        - 0.4824;
    Csf1 = 32.6457*exp((-(Re+1258.5)/926.2827)*(-(Re+1258.5)/926.2827))
        + 0.8251;
    Cl = (8.9964e-9)*Re + (8.3333e-8);
    Clp = 0.1056*exp(-0.9977/(Re-500)) - 0.1056;
    Clphi = -447.8853*Re + 3333.3;
    Csm1 = (1.3333e-5)*Re + (1.9717-14);
    Csm2 = 33.0106*exp(-0.6674/(Re-500)) - 33.0221;
    Cm = (3.3287e-6)*Re + (2.0833e-5);
    Cmq = -0.1737*exp(1818.2/(Re-500)) - 0.203;
    Cm0 = 58.0969*exp(-1.2017/(Re-500)) - 58.154;
    Cm1 = (1.3333e-5)*Re - (2.6818e-14);
    
    // Define trig functions
    c_a = cos(alpha);
    s_a = sin(alpha);
    s_2a = sin(2*alpha);
    c_2p = cos(2*phi);
    s_2p = sin(2*phi);
    
    // Compute force coefficients
	// axial-force coefficient (x)
    C_A = Ca*c_a;
    // side-force coefficient(y)
    C_SF = Csf1*s_a*c_2p;
    // normal-force coefficient(-z)
    C_N = Cn*s_a + Cn1*s_a*s_2p + r*l/(2*V)*Cnr;
	// Rolling-moment coefficient
    C_L = Cl*c_a + Clphi*s_a*s_2p + p*l/(2*V)*Clp;
    // Pitching-moment coefficient
    C_M = Cm*c_a + Cm1*s_a*c_2p + q*l/(2*V)*Cmq*s_a*s_a;
    // Yawing-moment coefficient
    C_SM = Csm1*s_2a*s_2p + Csm2*s_a*c_2p;
}