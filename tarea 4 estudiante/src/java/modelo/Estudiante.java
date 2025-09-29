package modelo;

import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import javax.swing.table.DefaultTableModel;

public class Estudiante {
    private int id_estudiante;
    private String carne;
    private String nombres;
    private String apellidos;
    private String direccion;
    private String telefono;
    private String correo_electronico;
    private int id_tipo_sangre;
    private String fecha_nacimiento; // usar String yyyy-MM-dd por simplicidad
    private String sangre;

    Conexion cn;

    public Estudiante() {}

    public Estudiante(int id_estudiante, String carne, String nombres, String apellidos, String direccion,
                      String telefono, String correo_electronico, int id_tipo_sangre, String fecha_nacimiento) {
        this.id_estudiante = id_estudiante;
        this.carne = carne;
        this.nombres = nombres;
        this.apellidos = apellidos;
        this.direccion = direccion;
        this.telefono = telefono;
        this.correo_electronico = correo_electronico;
        this.id_tipo_sangre = id_tipo_sangre;
        this.fecha_nacimiento = fecha_nacimiento;
    }

    // Getters/Setters
    public int getId_estudiante() { return id_estudiante; }
    public void setId_estudiante(int id_estudiante) { this.id_estudiante = id_estudiante; }
    public String getCarne() { return carne; }
    public void setCarne(String carne) { this.carne = carne; }
    public String getNombres() { return nombres; }
    public void setNombres(String nombres) { this.nombres = nombres; }
    public String getApellidos() { return apellidos; }
    public void setApellidos(String apellidos) { this.apellidos = apellidos; }
    public String getDireccion() { return direccion; }
    public void setDireccion(String direccion) { this.direccion = direccion; }
    public String getTelefono() { return telefono; }
    public void setTelefono(String telefono) { this.telefono = telefono; }
    public String getCorreo_electronico() { return correo_electronico; }
    public void setCorreo_electronico(String correo_electronico) { this.correo_electronico = correo_electronico; }
    public int getId_tipo_sangre() { return id_tipo_sangre; }
    public void setId_tipo_sangre(int id_tipo_sangre) { this.id_tipo_sangre = id_tipo_sangre; }
    public String getFecha_nacimiento() { return fecha_nacimiento; }
    public void setFecha_nacimiento(String fecha_nacimiento) { this.fecha_nacimiento = fecha_nacimiento; }
    public String getSangre() { return sangre; }
    public void setSangre(String sangre) { this.sangre = sangre; }

    // CRUD
    public DefaultTableModel leer() {
        DefaultTableModel tabla = new DefaultTableModel();
        try {
            cn = new Conexion();
            cn.abrir_conexion();
            String query = "SELECT e.id_estudiante, e.carne, e.nombres, e.apellidos, e.direccion, e.telefono, e.correo_electronico, e.id_tipo_sangre, e.fecha_nacimiento, t.sangre " +
                           "FROM estudiantes e LEFT JOIN tipos_sangre t ON e.id_tipo_sangre=t.id_tipo_sangre ORDER BY e.id_estudiante DESC;";
            ResultSet rs = cn.conexionBD.createStatement().executeQuery(query);
            String encabezado[] = {"ID","Carné","Nombres","Apellidos","Dirección","Teléfono","Correo","Id Sangre","Fecha Nac.","Sangre"};
            tabla.setColumnIdentifiers(encabezado);
            String datos[] = new String[10];
            while (rs.next()) {
                datos[0] = rs.getString("id_estudiante");
                datos[1] = rs.getString("carne");
                datos[2] = rs.getString("nombres");
                datos[3] = rs.getString("apellidos");
                datos[4] = rs.getString("direccion");
                datos[5] = rs.getString("telefono");
                datos[6] = rs.getString("correo_electronico");
                datos[7] = rs.getString("id_tipo_sangre");
                datos[8] = rs.getString("fecha_nacimiento");
                datos[9] = rs.getString("sangre");
                tabla.addRow(datos);
            }
            cn.cerrar_conexion();
        } catch (SQLException ex) {
            System.out.println("Error leer: " + ex.getMessage());
        }
        return tabla;
    }

    public int crear() {
        int retorno = 0;
        if (carne == null || !carne.matches("^E\\d{3}$")) {
            System.out.println("Carné inválido (debe ser E001..E999)");
            return 0;
        }
        try {
            cn = new Conexion();
            cn.abrir_conexion();
            String query = "INSERT INTO estudiantes (carne,nombres,apellidos,direccion,telefono,correo_electronico,id_tipo_sangre,fecha_nacimiento) VALUES (?,?,?,?,?,?,?,?);";
            PreparedStatement ps = cn.conexionBD.prepareStatement(query);
            ps.setString(1, carne);
            ps.setString(2, nombres);
            ps.setString(3, apellidos);
            ps.setString(4, direccion);
            ps.setString(5, telefono);
            ps.setString(6, correo_electronico);
            if (id_tipo_sangre == 0) ps.setNull(7, java.sql.Types.INTEGER); else ps.setInt(7, id_tipo_sangre);
            if (fecha_nacimiento == null || fecha_nacimiento.isEmpty()) ps.setNull(8, java.sql.Types.DATE); else ps.setString(8, fecha_nacimiento);
            retorno = ps.executeUpdate();
            cn.cerrar_conexion();
        } catch (SQLException ex) {
            System.out.println("Error crear: " + ex.getMessage());
        }
        return retorno;
    }

    public int actualizar() {
        int retorno = 0;
        if (carne == null || !carne.matches("^E\\d{3}$")) {
            System.out.println("Carné inválido (debe ser E001..E999)");
            return 0;
        }
        try {
            cn = new Conexion();
            cn.abrir_conexion();
            String query = "UPDATE estudiantes SET carne=?, nombres=?, apellidos=?, direccion=?, telefono=?, correo_electronico=?, id_tipo_sangre=?, fecha_nacimiento=? WHERE id_estudiante=?;";
            PreparedStatement ps = cn.conexionBD.prepareStatement(query);
            ps.setString(1, carne);
            ps.setString(2, nombres);
            ps.setString(3, apellidos);
            ps.setString(4, direccion);
            ps.setString(5, telefono);
            ps.setString(6, correo_electronico);
            if (id_tipo_sangre == 0) ps.setNull(7, java.sql.Types.INTEGER); else ps.setInt(7, id_tipo_sangre);
            if (fecha_nacimiento == null || fecha_nacimiento.isEmpty()) ps.setNull(8, java.sql.Types.DATE); else ps.setString(8, fecha_nacimiento);
            ps.setInt(9, id_estudiante);
            retorno = ps.executeUpdate();
            cn.cerrar_conexion();
        } catch (SQLException ex) {
            System.out.println("Error actualizar: " + ex.getMessage());
        }
        return retorno;
    }

    public int eliminar() {
        int retorno = 0;
        try {
            cn = new Conexion();
            cn.abrir_conexion();
            String query = "DELETE FROM estudiantes WHERE id_estudiante=?;";
            PreparedStatement ps = cn.conexionBD.prepareStatement(query);
            ps.setInt(1, id_estudiante);
            retorno = ps.executeUpdate();
            cn.cerrar_conexion();
        } catch (SQLException ex) {
            System.out.println("Error eliminar: " + ex.getMessage());
        }
        return retorno;
    }
}
