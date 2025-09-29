<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%@page import="javax.swing.table.DefaultTableModel" %>
<%@page import="modelo.Estudiante" %>
<%@page import="java.util.HashMap" %>
<%@page import="java.sql.*" %>
<%@page import="modelo.Conexion" %>
<!DOCTYPE html>
<html>
<head>
<meta charset="UTF-8">
<title>Estudiantes</title>
<link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.2/dist/css/bootstrap.min.css" rel="stylesheet">
</head>
<body class="bg-light">
<div class="container py-4">
  <div class="d-flex justify-content-between align-items-center mb-3">
    <h2 class="m-0">Estudiantes</h2>
    <button class="btn btn-success" data-bs-toggle="modal" data-bs-target="#modalEstudiante" onclick="nuevo()">Nuevo</button>
  </div>

  <%
    // Cargar tabla
    Estudiante est = new Estudiante();
    DefaultTableModel tabla = est.leer();

    // Cargar tipos de sangre para el <select>
    HashMap<String,String> tipos = new HashMap<>();
    try {
      Conexion cn = new Conexion();
      cn.abrir_conexion();
      ResultSet rs = cn.conexionBD.createStatement().executeQuery("SELECT id_tipo_sangre, sangre FROM tipos_sangre ORDER BY sangre;");
      while (rs.next()) tipos.put(rs.getString(1), rs.getString(2));
      cn.cerrar_conexion();
    } catch (SQLException e) { out.print("<!-- error tipos: " + e.getMessage() + " -->"); }
  %>

  <div class="table-responsive">
    <table class="table table-striped table-hover align-middle" id="tablaEstudiantes">
      <thead class="table-dark">
        <tr>
          <% for (int c=0;c<tabla.getColumnCount();c++){ %>
            <th><%= tabla.getColumnName(c) %></th>
          <% } %>
          <th>Acciones</th>
        </tr>
      </thead>
      <tbody>
        <% for (int r=0;r<tabla.getRowCount();r++){ %>
          <tr onclick="filaEditar(this)">
            <% for (int c=0;c<tabla.getColumnCount();c++){ %>
              <td><%= tabla.getValueAt(r,c) %></td>
            <% } %>
            <td>
              <button class="btn btn-sm btn-warning" onclick="event.stopPropagation(); filaEditar(this.closest('tr'))">Editar</button>
              <button class="btn btn-sm btn-danger" onclick="event.stopPropagation(); eliminarFila(this.closest('tr'))">Eliminar</button>
            </td>
          </tr>
        <% } %>
      </tbody>
    </table>
  </div>
</div>

<!-- Modal -->
<div class="modal fade" id="modalEstudiante" tabindex="-1" aria-hidden="true">
  <div class="modal-dialog modal-lg">
    <div class="modal-content">
      <form id="formEst" method="post" action="estudiantes.jsp" onsubmit="return validar()">
        <div class="modal-header">
          <h5 class="modal-title" id="modalTitulo">Nuevo estudiante</h5>
          <button type="button" class="btn-close" data-bs-dismiss="modal"></button>
        </div>
        <div class="modal-body">
          <input type="hidden" name="accion" id="accion" value="guardar">
          <input type="hidden" name="id_estudiante" id="id_estudiante">
          <div class="row g-3">
            <div class="col-sm-3">
              <label class="form-label">Carné *</label>
              <input class="form-control" id="carne" name="carne" maxlength="4" placeholder="E001" required>
            </div>
            <div class="col-sm-4">
              <label class="form-label">Nombres *</label>
              <input class="form-control" id="nombres" name="nombres" required>
            </div>
            <div class="col-sm-5">
              <label class="form-label">Apellidos *</label>
              <input class="form-control" id="apellidos" name="apellidos" required>
            </div>
            <div class="col-sm-6">
              <label class="form-label">Dirección</label>
              <input class="form-control" id="direccion" name="direccion">
            </div>
            <div class="col-sm-3">
              <label class="form-label">Teléfono</label>
              <input class="form-control" id="telefono" name="telefono">
            </div>
            <div class="col-sm-3">
              <label class="form-label">Correo</label>
              <input type="email" class="form-control" id="correo_electronico" name="correo_electronico">
            </div>
            <div class="col-sm-4">
              <label class="form-label">Tipo de sangre</label>
              <select class="form-select" id="id_tipo_sangre" name="id_tipo_sangre">
                <option value="">-- Seleccione --</option>
                <% for (String k : tipos.keySet()) { %>
                  <option value="<%=k%>"><%=tipos.get(k)%></option>
                <% } %>
              </select>
            </div>
            <div class="col-sm-4">
              <label class="form-label">Fecha Nacimiento</label>
              <input type="date" class="form-control" id="fecha_nacimiento" name="fecha_nacimiento">
            </div>
          </div>
        </div>
        <div class="modal-footer">
          <button type="button" class="btn btn-secondary" data-bs-dismiss="modal">Cancelar</button>
          <button type="submit" class="btn btn-primary">Guardar</button>
        </div>
      </form>
    </div>
  </div>
</div>

<script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.2/dist/js/bootstrap.bundle.min.js"></script>
<script>
  const modal = new bootstrap.Modal(document.getElementById('modalEstudiante'));
  function nuevo(){
    document.getElementById('formEst').reset();
    document.getElementById('accion').value = 'guardar';
    document.getElementById('modalTitulo').innerText = 'Nuevo estudiante';
  }
  function filaEditar(tr){
    const c = tr.children;
    // columnas: ID, Carné, Nombres, Apellidos, Dirección, Teléfono, Correo, Id Sangre, Fecha Nac., Sangre
    document.getElementById('accion').value = 'actualizar';
    document.getElementById('modalTitulo').innerText = 'Editar estudiante';
    document.getElementById('id_estudiante').value = c[0].innerText.trim();
    document.getElementById('carne').value = c[1].innerText.trim();
    document.getElementById('nombres').value = c[2].innerText.trim();
    document.getElementById('apellidos').value = c[3].innerText.trim();
    document.getElementById('direccion').value = c[4].innerText.trim();
    document.getElementById('telefono').value = c[5].innerText.trim();
    document.getElementById('correo_electronico').value = c[6].innerText.trim();
    document.getElementById('id_tipo_sangre').value = c[7].innerText.trim() || "";
    document.getElementById('fecha_nacimiento').value = c[8].innerText.trim() || "";
    modal.show();
  }
  function eliminarFila(tr){
    const id = tr.querySelector('td').innerText.trim();
    if (confirm('¿Desea eliminar el registro #' + id + '?')) {
      const f = document.createElement('form');
      f.method = 'post'; f.action = 'estudiantes.jsp';
      f.innerHTML = '<input type="hidden" name="accion" value="eliminar">'
                  + '<input type="hidden" name="id_estudiante" value="'+id+'">';
      document.body.appendChild(f); f.submit();
    }
  }
  function validar(){
    const carne = document.getElementById('carne').value.trim();
    const regex = /^E\d{3}$/;
    if (!regex.test(carne)){
      alert('El carné debe estar en formato E001..E999');
      return false;
    }
    return true;
  }
</script>

<%
  // Manejo POST (después del render, redirigir para evitar reenvío)
  String metodo = request.getMethod();
  if ("POST".equalsIgnoreCase(metodo)){
      String accion = request.getParameter("accion");
      Estudiante e = new Estudiante();
      if ("guardar".equals(accion)){
          e.setCarne(request.getParameter("carne"));
          e.setNombres(request.getParameter("nombres"));
          e.setApellidos(request.getParameter("apellidos"));
          e.setDireccion(request.getParameter("direccion"));
          e.setTelefono(request.getParameter("telefono"));
          e.setCorreo_electronico(request.getParameter("correo_electronico"));
          String idts = request.getParameter("id_tipo_sangre");
          e.setId_tipo_sangre((idts==null||idts.isEmpty())?0:Integer.parseInt(idts));
          e.setFecha_nacimiento(request.getParameter("fecha_nacimiento"));
          e.crear();
      } else if ("actualizar".equals(accion)){
          e.setId_estudiante(Integer.parseInt(request.getParameter("id_estudiante")));
          e.setCarne(request.getParameter("carne"));
          e.setNombres(request.getParameter("nombres"));
          e.setApellidos(request.getParameter("apellidos"));
          e.setDireccion(request.getParameter("direccion"));
          e.setTelefono(request.getParameter("telefono"));
          e.setCorreo_electronico(request.getParameter("correo_electronico"));
          String idts = request.getParameter("id_tipo_sangre");
          e.setId_tipo_sangre((idts==null||idts.isEmpty())?0:Integer.parseInt(idts));
          e.setFecha_nacimiento(request.getParameter("fecha_nacimiento"));
          e.actualizar();
      } else if ("eliminar".equals(accion)){
          e.setId_estudiante(Integer.parseInt(request.getParameter("id_estudiante")));
          e.eliminar();
      }
      response.sendRedirect("estudiantes.jsp");
  }
%>
</body>
</html>
