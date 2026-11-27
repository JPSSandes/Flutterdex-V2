using Microsoft.AspNetCore.Mvc;

namespace Flutterdex.Api.Controllers;

[ApiController]
[Route("api/[controller]")]
public class StatusController : ControllerBase
{
    [HttpGet]
    public IActionResult Obter()
    {
        return Ok(new
        {
            Mensagem = "Flutterdex API no ar!",
            HorarioServidor = DateTime.Now
        });
    }
}