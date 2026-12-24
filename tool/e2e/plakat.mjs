// Der Streifen mit den Plakaten auf der Startseite. Vor den Akten stehen Geschichte, Einsätze, Altstadt und
// Puppenhaus: Auf dem Handy liegt eine Akte damit außerhalb des Bildes und entsteht erst beim Blättern.

/** Blättert den Streifen seitwärts, bis das Plakat [plakat] ganz im Bild steht, wie mit dem Finger. */
export async function plakatInsBild(page, plakat) {
  const erstes = page.getByRole('button', { name: 'Die andere Hälfte', exact: true });
  await erstes.waitFor({ state: 'attached', timeout: 30000 });
  await page.waitForTimeout(600);
  const streifen = await erstes.boundingBox();
  const breite = page.viewportSize().width;
  await page.mouse.move(streifen.x + streifen.width / 2, streifen.y + 60);
  for (let i = 0; i < 25; i++) {
    if (await plakat.count() === 1) {
      const box = await plakat.boundingBox();
      if (box && box.x >= 0 && box.x + box.width <= breite && box.width > 80) return;
    }
    await page.mouse.wheel(110, 0);
    await page.waitForTimeout(350);
  }
  throw new Error('Das Plakat kommt beim Blättern nicht ins Bild');
}
