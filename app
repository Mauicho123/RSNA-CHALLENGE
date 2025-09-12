# app.py

import streamlit as st
import pandas as pd
import firebase_admin
from firebase_admin import credentials, firestore

# Comprobar si la app de Firebase ya ha sido inicializada para evitar errores
if not firebase_admin._apps:
    # Este es un truco para que Streamlit reconozca tus credenciales de Google
    # Si tienes un archivo credentials.json, lo puedes usar. Para este ejemplo,
    # simulamos una configuración. En producción, usarías un método más seguro.
    cred = credentials.Certificate({
        "type": "service_account",
        "project_id": "your-project-id", # Reemplaza con tu Project ID de Firebase
        "private_key_id": "your-private-key-id",
        "private_key": "your-private-key".replace('\\n', '\n'),
        "client_email": "your-client-email",
        "client_id": "your-client-id",
        "auth_uri": "https://accounts.google.com/o/oauth2/auth",
        "token_uri": "https://oauth2.googleapis.com/token",
        "auth_provider_x509_cert_url": "https://www.googleapis.com/oauth2/v1/certs",
        "client_x509_cert_url": "your-client-x509-cert-url"
    })
    firebase_admin.initialize_app(cred)

# Obtener una referencia a la base de datos Firestore
db = firestore.client()

# Título de la aplicación
st.title("👨‍⚕️ Prototipo de App para Carga de Estudios")

# Descripción para el usuario
st.markdown("""
Esta es una aplicación prototipo para cargar estudios médicos al sistema.
Puedes subir archivos con formatos como `.dcm`, `.nii`, `.png`, etc.
""")

st.markdown("---")

# Sección para subir archivos
# st.file_uploader permite a los usuarios subir uno o varios archivos
uploaded_file = st.file_uploader(
    "Selecciona un archivo de estudio",
    type=["dcm", "nii", "png", "jpg", "jpeg", "csv"],
    accept_multiple_files=True
)

# Manejar los archivos subidos
if uploaded_file:
    st.success(f"¡Archivos recibidos! Se cargaron {len(uploaded_file)} archivo(s).")
    
    # Creamos una lista para guardar los datos de los archivos para la tabla
    file_info = []
    
    for file in uploaded_file:
        file_info.append({
            "Nombre del Archivo": file.name,
            "Tipo de Contenido": file.type,
            "Tamaño (KB)": round(file.size / 1024, 2)
        })

        # Preparamos los datos para guardarlos en Firestore
        file_data = {
            "nombre": file.name,
            "tipo_contenido": file.type,
            "tamano_kb": round(file.size / 1024, 2),
            "fecha_subida": firestore.SERVER_TIMESTAMP
        }

        try:
            # Añadir un nuevo documento a la colección 'estudios'
            doc_ref = db.collection("estudios").add(file_data)
            st.success(f"Archivo '{file.name}' guardado en Firestore. ID del documento: {doc_ref[1].id}")
        except Exception as e:
            st.error(f"Error al guardar el archivo en Firestore: {e}")

    # Convertimos la lista a un DataFrame de pandas para mostrarla como una tabla
    df = pd.DataFrame(file_info)
    st.write("Información de los archivos subidos:")
    st.dataframe(df)

    # Aquí es donde iría la lógica para procesar los archivos,
    # por ejemplo, guardarlos en un servidor o un bucket de almacenamiento.
    st.info("Este es un prototipo. La lógica para procesar y almacenar los estudios se implementaría aquí.")

else:
    # Mensaje cuando no se ha subido ningún archivo
    st.warning("Por favor, sube un archivo para comenzar.")
