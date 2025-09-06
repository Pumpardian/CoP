#include <iostream.h>
#include <conio.h>
#include <stdio.h>

extern "C" void drawLine(int x1, int y1, int x2, int y2);
extern "C" void drawCircle(int x, int y, int r);
extern "C" void drawRectangle(int x1, int y1, int x2, int y2);
extern "C" void saveImage();
extern "C" void loadImage();
extern "C" void displayImage();
extern "C" void iColor();
extern "C" void dColor();
extern "C" void initializeImage();

unsigned char choice = 1;
unsigned char _color = 10;
unsigned char* _imageData;

void showMenu()
{
	cout << "Menu:\n";
	cout << "1. Draw a line\n";
	cout << "2. Draw a circle\n";
	cout << "3. Draw a rectangle\n";
	cout << "4. Save image\n";
	cout << "5. Load image\n";
	cout << "(+/-) to change color\n";
	cout << "Anything else to exit\n";
}

void main()
{
	/*for (unsigned int i = 0; i < 64000; ++i)
	{
		_imageData[i] = 10;
	}*/

	_imageData = new unsigned char[60000];
	for (unsigned int i = 0; i < 60000; ++i)
	{
		_imageData[i] = 1;
	}

	//initializeImage();
	//drawCircle(50,50,45);

	do
	{
		showMenu();
		cin >> choice;

		switch (choice)
		{
		case '1':
			drawLine(10,10,80,40);
			break;
		case '2':
			drawCircle(50,50,25);
			break;
		case '3':
			drawRectangle(10,10,80,40);
			break;
		case '4':
			saveImage();
			break;
		case '5':
			loadImage();
			break;
		case '+':
			iColor();
			break;
		case '-':
			dColor();
			break;
		default:
			break;
		}
	} while ((choice >= '1' && choice <= '5') || choice == '+' || choice == '-');

	displayImage();
	delete _imageData;
}