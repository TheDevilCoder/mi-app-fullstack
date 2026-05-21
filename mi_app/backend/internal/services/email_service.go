package services

import (
	"bytes"
	"html/template"
	"net/smtp"
	"os"
)

// Función de envío de mail anterior que armaba el mail en el cuerpo de la función
// ahora se cambió a obtener el html de la carpeta internal/templates/xxxxxxxxx.html

// func SendResetEmail(to string, token string) error {

// 	from := os.Getenv("SMTP_EMAIL")
// 	password := os.Getenv("SMTP_PASSWORD")
// 	host := os.Getenv("SMTP_HOST")
// 	port := os.Getenv("SMTP_PORT")

// 	// msg := "Subject: Reset Password\n\n" +
// 	// 	"Tu token es: " + token
// 	// Se reemplaza el envío de token via mail por el envío de un link de reseteo

// 	// Envío de link para reseteo de clave/password
// 	resetLink := "http://localhost:3000/reset-password?token=" + token

// msg := "Subject: Reset Password\r\n" +
// 	"Content-Type: text/plain; charset=UTF-8\r\n\r\n" +
// 	"Hola 👋\n\n" +
// 	"Para restablecer tu contraseña hacé click en el siguiente link:\n\n" +
// 	resetLink + "\n\n" +
// 	"Este link expira en 15 minutos."
// 	// FIN Envío de link para reseteo de clave/password

// 	auth := smtp.PlainAuth("", from, password, host)

// 	err := smtp.SendMail(
// 		host+":"+port,
// 		auth,
// 		from,
// 		[]string{to},
// 		[]byte(msg),
// 	)

// 	return err
// }
// Fin de Función de envío de mail anterior que armaba el mail en el cuerpo de la función

// func SendResetEmail(to string, token string) error {
func SendResetEmail(to string, resetLink string) error {
	from := os.Getenv("SMTP_EMAIL")
	password := os.Getenv("SMTP_PASSWORD")
	host := os.Getenv("SMTP_HOST")
	port := os.Getenv("SMTP_PORT")

	// Armamos URL completa
	//resetLink := "http://localhost:8080/test-reset?token=" + token
	// borrado a pedido de chat gpt
	// resetLink := "http://localhost:3000/reset-password?token=" + token
	// fmt.Println("resetLink: ", resetLink)

	tmpl, err := template.ParseFiles(
		"internal/templates/reset_password.html",
	)

	if err != nil {
		return err
	}

	var body bytes.Buffer

	err = tmpl.Execute(
		&body,
		map[string]string{
			"ResetLink": resetLink,
		},
	)

	if err != nil {
		return err
	}

	msg := "MIME-version: 1.0;\r\n" +
		"Content-Type: text/html; charset=UTF-8;\r\n" +
		"Subject: Reset Password\r\n\r\n" +
		body.String()

	auth := smtp.PlainAuth(
		"",
		from,
		password,
		host,
	)

	return smtp.SendMail(
		host+":"+port,
		auth,
		from,
		[]string{to},
		[]byte(msg),
	)
}
