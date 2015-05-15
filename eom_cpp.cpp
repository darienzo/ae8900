/*
 * Chaff equations of motion
 *
 * Determine derivative of state variables based on chaff flight
 * dynamics
 */
#include <iostream>
using namespace std;

void eom_cpp( DifferentialEquation *f ){
  /*
   * Based on Robert Stengel's [1] Flight Dynamics slides:
   * http://www.princeton.edu/~stengel/MAE331Lecture10.pdf
   *
% Input:
   *   Time t
   *   State vector x:
   *     x(1) = u
   *     x(2) = v
   *     x(3) = w
   *     x(4) = p (roll-rate)
   *     x(5) = q (pitch-rate)
   *     x(6) = r (yaw-rate)
   *     x(7) = xi (x in inertial frame)
   *     x(8) = yi (y in inertial frame)
   *     x(9) = zi (z in inertial frame)
   *     x(10) = phi (roll)
   *     x(11) = theta (pitch)
   *     x(12) = psi (yaw)
   *     x(13) = V (total velocity)
   *     x(14) = alpha (angle of attack)
   * 
   * Output:
   *   Time derivative of state vector x
   * 
   * Calls:
   *   atmos.m
   *   dcm.m
   */
    
    // Define variables
    DifferentialState              u;    // x-velocity
    DifferentialState              v;    // y-velocity
    DifferentialState              w;    // z-velocity
    DifferentialState              p;    // roll rate
    DifferentialState              q;    // pitch rate
    DifferentialState              r;    // yaw rate
    DifferentialState              xi;    // inertial x
    DifferentialState              yi;    // inertial y
    DifferentialState              zi;    // inertial z
    DifferentialState              phi;    // roll angle
    DifferentialState              theta;    // pitch angle
    DifferentialState              psi;    // yaw angle
    DifferentialState              V;    // total velocity
    DifferentialState              alpha;    // angle of attack
    DifferentialState              beta;    // angle of tilt
    
    const double g = 9.81;          // gravitational constant, m/s^2
    const double m = 2.4494e-7; 	// mass, kg (5.40e-7 lb)
    const double Ixx = 2.5761e-16;  // roll moment of inertia, kg*m^2 (19.0e-17 slug*ft^2)
    const double Iyy = 4.1759e-11;  // pitch moment of inertia, kg*m^2 (3.08e-11 slug*ft^2)
    const double Izz = Iyy;         // yaw moment of inertia, kg*m^2
    const double Ixz = 0.0;         // product moment of inertia, kg*m^2
    const double Ixy = 0.0;         // product moment of inertia, kg*m^2
    const double Iyz = 0.0;         // product moment of inertia, kg*m^2
    const double c = 0.0001524;     // reference width, m (0.006 in)
    const double l = 0.045212;      // reference length, m (1.78 in)
    const double S = c*l;           // reference area, m^2
    
    int list_size = 5;
    double Re_list[5] = {375, 750, 1500, 3000, 6000};
    IntermediateState Cx_data[5] = {-5.5, -2.6, -1.3, -0.7, -0.4};

    IntermediateState   Cx;
    IntermediateState   Cy;
    IntermediateState   Cz;
    IntermediateState   Cl;
    IntermediateState   Cm;
    IntermediateState   Cn;
    IntermediateState   rho;
    IntermediateState   mu;
    IntermediateState   qbar;
    IntermediateState   qbarS;
    IntermediateState   Re;
    IntermediateState   X;
    IntermediateState   Y;
    IntermediateState   Z;
    IntermediateState   L;
    IntermediateState   M;
    IntermediateState   N;
    IntermediateState   c_phi;
    IntermediateState   s_phi;
    IntermediateState   c_th;
    IntermediateState   s_th;
    IntermediateState   c_psi;
    IntermediateState   s_psi;

    IntermediateState  d_u;
    IntermediateState  d_v;
    IntermediateState  d_w;
    IntermediateState  d_p;
    IntermediateState  d_q;
    IntermediateState  d_r;
    IntermediateState  d_xi;
    IntermediateState  d_yi;
    IntermediateState  d_zi;
    IntermediateState  d_phi;
    IntermediateState  d_theta;
    IntermediateState  d_psi;
    IntermediateState  d_V;
    IntermediateState  d_alpha;
    IntermediateState  d_beta;
    
    IntermediateState Ca, Cn1, Cnr, Csf1, Clp, Clphi, Csm1, Csm2,
            Cmq, Cm0, Cm1;
    IntermediateState c_a, s_a, s_2a, c_2p, s_2p;
    
    // Get qbarS
    rho = 1;
    mu = 1;
    qbar = 0.5*rho*V*V;
    qbarS = qbar*S;
    Re = rho*V*c/mu;
    
    // Define trig functions
    c_phi = cos(phi);
    s_phi = sin(phi);
    c_th = cos(theta);
    s_th = sin(theta);
    c_psi = cos(psi);
    s_psi = sin(psi);
    
    c_a = cos(alpha);
    s_a = sin(alpha);
    s_2a = sin(2*alpha);
    c_2p = cos(2*phi);
    s_2p = sin(2*phi);
    
    // Get force coefficients
    //aerodata(alpha, phi, Re, p, q, r, l, V, Cx, Cy, Cz, Cl, Cm, Cn);
    Cx = -2*c_a;
    Cy = 1*s_a*c_2p;
    Cz = 15*s_a + 1*s_a*s_2p + r*l/(2*V)*(-0.5);
    //Cl = (1e-5)*cos(alpha) + (-1e6)*sin(alpha)*sin(2*phi) + p*l/(2*V)*(-5e-5);
    Cm = 0.006*c_a + 0.01*s_a*c_2p + q*l/(2*V)*(-1)*s_a*s_a;
    Cn = 0.02*s_2a*s_2p + (-0.025)*s_a*c_2p;
    
    //Cx = 0.00;
    //Cy = 0.00;
    //Cz = 0.00;
    Cl = 0.000;
    //Cm = 0.00;
    //Cn = 0.00;
    
    // Get forces    
    X = Cx*qbarS;
    Y = Cy*qbarS;
    Z = -Cz*qbarS;
    L =	Cl*qbarS*l;
    M =	Cm*qbarS*c;
    N =	Cn*qbarS*l;
    
    // Get derivatives
    d_u = X/m - g*s_th + r*v - q*w;
    d_v = Y/m + g*s_th*c_phi - r*u + p*w;
    d_w = Z/m + g*c_th*c_phi + q*u - p*v;

    d_p = L/Ixx;
    d_q = (M + (Izz-Ixx)*p*r)/Iyy;
    d_r = (N + (Ixx-Iyy)*p*q)/Izz;
    
    d_xi = w*(s_phi*s_psi + c_phi*c_psi*s_th) - v*(c_phi*s_psi - c_psi*s_phi*s_th) + c_psi*c_th*u;
    d_yi = v*(c_phi*c_psi + s_phi*s_psi*s_th) - w*(c_psi*s_phi - c_phi*s_psi*s_th) + c_th*s_psi*u;
    d_zi = s_th*u - c_phi*c_th*w - c_th*s_phi*v;

    d_phi = p + (q*s_phi + r*c_phi)*tan(theta);
    d_theta = q*c_phi - r*s_phi;
    d_psi = (q*s_phi + r*c_phi)/c_th;

    d_V = (u*d_u + v*d_v + w*d_w)/V;
    d_alpha = (u*d_w - w*d_u)/(u*u + w*w);
    d_beta = (d_v*V - v*d_V)/(V*V*cos(beta));
    
	// Set derivatives
	*f << dot(u) == d_u;
	*f << dot(v) == d_v;
	*f << dot(w) == d_w;
	*f << dot(p) == d_p;
	*f << dot(q) == d_q;
	*f << dot(r) == d_r;
	*f << dot(xi) == d_xi;
	*f << dot(yi) == d_yi;
	*f << dot(zi) == d_zi;
	*f << dot(phi) == d_phi;
	*f << dot(theta) == d_theta;
	*f << dot(psi) == d_psi;
	*f << dot(V) == d_V;
	*f << dot(alpha) == d_alpha;
	*f << dot(beta) == d_beta;

}
/*
double lin_interp(double xdata[], double ydata[], int N, double x) {
    double y;
    
    if(x <= xdata[0]) {
        y = ydata[0];
    } else if(x >= xdata[N-1]) {
        y = ydata[N];
    }
    for(int j = 0; j < N-1; j++) {
        if(x>xdata[j] && x<xdata[j+1]) {
            y = (1 - x)*xdata[j] + x*xdata[j+1];
        }
    }
    return y;
}
 */
